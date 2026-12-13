# Update the PowerShell 7 install that Windows sshd and Windows Terminal use.
#
# PowerShell 7 is not a winget package: the `Microsoft.PowerShell` id resolves to
# the msixbundle, whose install directory name carries the version and therefore
# disappears on every update, which breaks sshd's cached DefaultShell path. This
# re-extracts the official win-x64 zip into %ProgramFiles%\PowerShell\7, the
# version-free path sshd stores and Windows Terminal probes.
#
# Run from an elevated prompt (Program Files needs it):
#   pwsh -File scripts/update-powershell.ps1
# `chezmoi apply` installs the zip when it is missing but leaves an existing
# install alone.

. (Join-Path $PSScriptRoot 'lib\powershell.ps1')

Install-PowerShellZip -Force
