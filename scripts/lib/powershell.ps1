# PowerShell 7 is deliberately not a winget package. The `Microsoft.PowerShell`
# id that winget resolves is the msixbundle, and an MSIX install lives in
# `%ProgramFiles%\WindowsApps\Microsoft.PowerShell_<version>_x64__...`, so the
# directory name carries the version and moves on every update. Windows sshd
# caches `HKLM:\SOFTWARE\OpenSSH\DefaultShell` and refuses every login once that
# path disappears, so the official win-x64 zip is extracted into the version-free
# `%ProgramFiles%\PowerShell\7` instead. Windows Terminal probes
# `%ProgramFiles%\PowerShell\` for its "PowerShell 7" profile too.

function Get-PowerShellDir {
    param([string]$ProgramFiles = $env:ProgramFiles)

    return (Join-Path $ProgramFiles 'PowerShell\7')
}

function Test-IsElevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-InstalledPowerShellVersion {
    param(
        [Parameter(Mandatory)]
        [string]$Dir
    )

    $exe = Join-Path $Dir 'pwsh.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        return $null
    }
    try {
        return (& $exe -NoProfile -NonInteractive -Command '$PSVersionTable.PSVersion.ToString()').Trim()
    } catch {
        return $null
    }
}

function Get-LatestPowerShellRelease {
    $release = Invoke-RestMethod `
        -Uri 'https://api.github.com/repos/PowerShell/PowerShell/releases/latest' `
        -TimeoutSec 60
    if (-not $release.tag_name) {
        throw 'the GitHub API returned no release tag for PowerShell'
    }
    return [pscustomobject]@{
        Tag     = $release.tag_name
        Version = $release.tag_name.TrimStart('v')
    }
}

# Puts the install directory on the persisted user PATH and on this process's
# PATH. Comparing whole entries keeps a path that is a prefix of another one
# from being treated as present.
function Add-PowerShellPath {
    param(
        [Parameter(Mandatory)]
        [string]$Dir
    )

    $target = $Dir.TrimEnd('\')
    $separator = [IO.Path]::PathSeparator
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $entries = @()
    if ($userPath) {
        $entries = @($userPath -split $separator | Where-Object { $_ })
    }
    if (-not ($entries | Where-Object { $_.TrimEnd('\') -ieq $target })) {
        [Environment]::SetEnvironmentVariable('Path', (@($target) + $entries) -join $separator, 'User')
    }
    $session = @($env:Path -split $separator | Where-Object { $_ })
    if (-not ($session | Where-Object { $_.TrimEnd('\') -ieq $target })) {
        $env:Path = "$target$separator$env:Path"
    }
}

# Idempotent: a machine that already runs the current release is left alone, so
# repeated applies do not need the network. `-Force` re-downloads regardless.
function Install-PowerShellZip {
    param(
        [string]$Dir = (Get-PowerShellDir),
        [switch]$Force
    )

    $latest = Get-LatestPowerShellRelease
    $current = Get-InstalledPowerShellVersion -Dir $Dir
    if ($current -eq $latest.Version -and -not $Force) {
        Write-Host "already installed: PowerShell $current ($Dir)"
        Add-PowerShellPath -Dir $Dir
        return $current
    }

    if (-not (Test-IsElevated)) {
        throw "installing PowerShell $($latest.Version) into $Dir needs an elevated shell"
    }

    $zipName = "PowerShell-$($latest.Version)-win-x64.zip"
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('pwsh-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    try {
        $zip = Join-Path $tmp $zipName
        $hashFile = Join-Path $tmp 'hashes.sha256'
        $base = "https://github.com/PowerShell/PowerShell/releases/download/$($latest.Tag)"

        Write-Host "downloading: $zipName"
        Invoke-WebRequest -Uri "$base/$zipName" -OutFile $zip -TimeoutSec 900
        Invoke-WebRequest -Uri "$base/hashes.sha256" -OutFile $hashFile -TimeoutSec 120

        $line = Select-String -Path $hashFile -Pattern ([regex]::Escape($zipName)) |
            Select-Object -First 1
        if (-not $line) {
            throw "no checksum for $zipName in hashes.sha256"
        }
        $expected = ($line.Line -split '\s+')[0].ToUpperInvariant()
        $actual = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
        if ($actual -ne $expected) {
            throw "checksum mismatch for $zipName (expected $expected, got $actual)"
        }

        $new = Join-Path $tmp 'new'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $new)
        Get-ChildItem -LiteralPath $new -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

        # A running pwsh.exe cannot be overwritten in place, so swap whole
        # directories and put the old one back if the move fails.
        $old = $null
        if (Test-Path -LiteralPath $Dir) {
            $old = "$Dir.old-" + (Get-Date -Format 'yyyyMMddHHmmss')
            Move-Item -LiteralPath $Dir -Destination $old -Force
        }
        try {
            Move-Item -LiteralPath $new -Destination $Dir -Force
        } catch {
            if ($old) {
                Move-Item -LiteralPath $old -Destination $Dir -Force -ErrorAction SilentlyContinue
            }
            throw
        }
        if ($old) {
            Remove-Item -LiteralPath $old -Recurse -Force -ErrorAction SilentlyContinue
        }

        Add-PowerShellPath -Dir $Dir
        $version = Get-InstalledPowerShellVersion -Dir $Dir
        if (-not $version) {
            throw "PowerShell $($latest.Version) does not start after extraction"
        }
        Write-Host "installed: PowerShell $version ($Dir)"
        return $version
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
