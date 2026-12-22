# dotfiles

[English](README.md) | [简体中文](README.zh-CN.md)

chezmoi-managed dotfiles for **Ubuntu 26.04+** (including WSL2), **macOS** and
**Windows 11 26H2+**.

Design principles:

- **Developer experience first** — the shell, prompt, editor, terminal and
  Git/SSH tooling are configured together so a fresh machine feels familiar
  immediately: `fd`/`bat` under their upstream names, a Catppuccin theme
  everywhere, `fzf` history search, SSH connection reuse, Git LFS and delta,
  and one `chezmoi apply` to repair the whole setup.
- **Catppuccin Mocha everywhere** — every CLI/TUI tool with an official
  Catppuccin port uses the Mocha flavor with the mauve accent: bat, btop,
  delta, eza, fish, fzf, lazygit, Neovim, OpenCode, PowerShell, Spacemacs,
  Starship, tmux, VS Code, yazi and Zellij. The terminals and Windows Terminal
  already use it.
  Neovim uses the official `catppuccin/nvim` plugin through Neovim 0.12's
  built-in `vim.pack`, so no third-party plugin manager is involved. Neovim
  0.11 (Ubuntu 26.04) has no `vim.pack` and keeps the default colors.
- **Package manager first** — apt on Ubuntu/WSL, Homebrew on macOS, winget on
  Windows. Upstream installers are only a fallback for tools a distro does not
  package.
- **One file where one file is enough** — a single fish config, a single
  Starship config, a single Git config, a single Neovim config. Templates are
  used only where values or OS differences require them.
- **One primary terminal per desktop** — Windows Terminal on Windows
  (PowerShell 7 by default, plus WSL2 Ubuntu) and Ghostty on macOS. WezTerm
  remains available for WSL-only sessions. Ubuntu Server and WSL render in the
  client terminal.
- **fish first** on Ubuntu and macOS: installed, configured, and set as the
  login shell.
- **Emacs everywhere** — Emacs plus Spacemacs (`~/.emacs.d`) on all platforms.
- **One command per machine** to restore everything.

## One-command restore

This repository is configured for `github.com/best-cloud/dotfiles`. If you
fork it, update the URLs in `bootstrap.sh.tmpl`, `bootstrap.ps1.tmpl`, and here,
then regenerate the entry points with `scripts/render-bootstrap.sh`.

### Ubuntu Server, WSL2, macOS

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/best-cloud/dotfiles/main/bootstrap.sh)"
```

From a local checkout:

```sh
./bootstrap.sh
```

### Windows 11 (PowerShell)

```powershell
irm https://raw.githubusercontent.com/best-cloud/dotfiles/main/bootstrap.ps1 | iex
```

From a local checkout:

```powershell
powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

Both bootstraps install chezmoi if needed, then run `chezmoi init --apply`.
chezmoi itself comes from Homebrew or winget where available, and from its
official installer on Linux (apt does not package it). Both bootstraps install
Git first when it is missing (plus `curl` on minimal Linux images), because the
first `chezmoi init` clones this repository with git. On first run you are
prompted once for your name and email (used by Git) and whether to install the
optional apps; those answers are stored in `~/.config/chezmoi/chezmoi.toml`.

The Unix bootstrap also accepts `--repo URL` and `--ref REF` (or the
`CHEZMOI_REPO` / `CHEZMOI_REF` environment variables), and the Windows
bootstrap accepts `-Repo` and `-Ref`. Use `--ref` to install a branch or tag
other than the default branch from a clone; when no repo override is given and
a local checkout exists, the checkout itself is the source and `--ref` is
ignored. `--help` prints the Unix usage.
The bootstrap warns, but continues, when the host predates Ubuntu 26.04 or
Windows 11. It also avoids prompting for sudo on macOS, where no apt phase
exists.

The generated config also records `sourceDir`. Without that, a bootstrap from a
local checkout would leave later `chezmoi apply`/`chezmoi status` calls looking
in the default source (`~/.local/share/chezmoi`), which does not exist.

`bootstrap.sh` asks for your sudo password once up front so the apt phase does
not stop halfway through.

On WSL2, `bootstrap.sh` also enables systemd by merging `systemd=true` into the
`[boot]` section of `/etc/wsl.conf`; the rest of the file (`[automount]`,
`[interop]`, `[user]`, …) is preserved and the edit is skipped when it is already
correct. WSL reads this file only when the distribution starts, so run
`wsl --shutdown` from Windows and reopen Ubuntu afterwards. Until that restart
WSL may still run without systemd, so the first apt phase uses a temporary no-op
`systemctl` and a temporary `policy-rc.d` (exit 101) so packages such as
`openssh-server` finish configuring without starting services on ports the
Windows host already owns; the socket and service drop-ins take effect after the
restart. If Ollama was installed during the same bootstrap, enable its service
after the restart with `sudo systemctl enable --now ollama` (the installer
writes the unit but cannot enable it while systemd is not running).

### Repository URL

The bootstraps use `https://github.com/best-cloud/dotfiles.git`. If you fork
or rename the repository, update `REPO` in `bootstrap.sh.tmpl`, `$Repo` in
`bootstrap.ps1.tmpl`, and the URLs above, then run
`scripts/render-bootstrap.sh`.

For a private repository, make sure the fresh machine can authenticate to
GitHub (SSH key or `gh auth login`), or pass an SSH URL through
`CHEZMOI_REPO`.

## What gets installed

| | Ubuntu / WSL2 (apt) | macOS (Homebrew) | Windows 11 (winget) |
|---|---|---|---|
| Shell / prompt | fish, starship | fish, starship | PowerShell 7, Starship |
| Core CLI | git, git-lfs, curl, wget, build-essential, unzip, zip, zstd, bsdextrautils (col) | git, git-lfs, wget | Git, Git LFS |
| Modern CLI | ripgrep, fd-find, bat, eza, fzf, zoxide, jq, tree, htop, btop, tmux | ripgrep, fd, bat, eza, fzf, zoxide, jq, tree, htop, btop, tmux | ripgrep, fd, bat, eza, fzf, zoxide, jq |
| File manager | yazi (upstream musl binary) + file, 7zip, poppler-utils, resvg, ImageMagick, wl-clipboard, xclip | yazi + sevenzip, poppler, resvg, ImageMagick | yazi (`sxyazi.yazi`) + 7-Zip, Poppler, resvg, ImageMagick (`file` from Git for Windows) |
| Editors / multiplexers | neovim, emacs, zellij | neovim, emacs, zellij, VS Code | Neovim, Emacs, Zellij, VS Code |
| Dev tools | gh, direnv, uv, AWS CLI, AWS CDK, lazygit, delta, rclone, mosh, Blender | gh, direnv, uv, AWS CLI, AWS CDK, lazygit, delta, rclone, mosh, Blender, WeChat DevTools, Postman | gh, direnv, uv, AWS CLI, AWS CDK, lazygit, delta, rclone, Blender, Comfy Desktop, WeChat DevTools, Postman (mosh via WSL) |
| Containers | Docker Engine (`docker.io`, `docker-compose-v2`, `docker-buildx`) on Ubuntu Server; Docker Desktop via WSL2 | Docker Desktop | Docker Desktop |
| Node.js | fnm (upstream installer) + Node.js LTS | fnm (Homebrew) + Node.js LTS | fnm (winget) + Node.js LTS |
| AI / Python tooling | opencode, ruff, ollama | opencode, ruff, ollama | OpenCode, Ruff (ollama via WSL) |
| Formatters / linters | prettier, shfmt, shellcheck | prettier, shfmt, shellcheck | Prettier, shfmt, ShellCheck |
| Media | ffmpeg (`ffmpeg`/`ffprobe`) | ffmpeg (`ffmpeg`/`ffprobe`) | Gyan.FFmpeg (official builds) |
| Language runtime | lua (`lua5.4`) | lua | Lua (`DEVCOM.Lua`) |
| Optional daily-use apps | see below (CLI tools) | see below | see below |
| Terminal | — (client terminal) | Ghostty | Windows Terminal, WezTerm |
| Remote access | openssh-server (Ubuntu Server 22, WSL 2222), mosh | mosh | Windows OpenSSH Server (22), firewall for 22 + WSL 2222/mosh |
| WSL2 / Ubuntu | — (native) | — | Microsoft.WSL + latest Ubuntu LTS |
| Terminal font | — (client terminal) | JetBrainsMono Nerd Font | JetBrainsMono Nerd Font |
| Editor config | Spacemacs in `~/.emacs.d` | Spacemacs in `~/.emacs.d` | Spacemacs in `%USERPROFILE%\.emacs.d` |

On Windows, the OpenSSH Server is a Windows capability rather than a winget
package.

The Linux install script always checks apt first. If the release does not
package a tool, it falls back to the upstream installer: `starship`, `uv` and
`fnm` use their install scripts, zellij and yazi use their GitHub release
binaries, `ruff` uses `uv tool install`, and prettier uses npm. Ollama and
OpenCode are not packaged by apt at all, so they use their upstream installers.
`eza`, `lazygit` and `git-delta` are installed from apt when the release
provides them; otherwise the script prints a warning and continues, and the
config still works without them (`core.pager` falls back to `less`). apt
installs are retried one package at a time when a batch fails, so one
unavailable package does not block the rest of the list.

`wslu`/`wslview` is not packaged by Ubuntu 26.04, so the Linux script does not
try to install it. If you install `wslu` manually, fish detects `wslview` and
sets `BROWSER`, so `gh auth login`, AWS SSO and `open`-style tools open links in
the Windows browser. macOS and Windows have their own URL handlers.

`fd` and `bat` are installed from Ubuntu's `fd-find` and `bat` packages, whose
binaries are named `fdfind` and `batcat`. The Linux script links them into
`~/.local/bin` as `fd` and `bat` so the upstream names work in scripts, fzf,
Emacs and non-fish shells; the fish wrappers remain as a fallback on older
machines.

`git-lfs` is in all three lists and its clean/smudge filters are written
directly in `dot_gitconfig.tmpl` instead of by `git lfs install`. That keeps
`chezmoi apply` from deleting the filters from the managed `.gitconfig`. The
package scripts verify `git-lfs` and fail the run when it is missing, so LFS
repositories never silently check out pointer files.

`git-delta` is the Git pager and `interactive.diffFilter` on every platform,
with the Catppuccin Mocha syntax theme. `core.pager` uses
`delta || less -FRX`, so a machine where the delta install failed still has a
working pager.

`bsdextrautils` is a Linux-only dependency: it provides `col`, which the fish
`MANPAGER` pipeline uses to strip overstrike codes before `bat` renders a man
page. macOS ships `col` with the base system, and fish is not managed on
Windows, so the package has no counterpart in the Homebrew or winget lists.

Docker Desktop is installed on Windows (`Docker.DockerDesktop`) and macOS
(`docker-desktop` cask). On Windows it is the engine for both Windows and the
WSL2 Ubuntu distribution: the Windows install script enables WSL integration
for Ubuntu, so `docker` and `docker compose` inside WSL talk to Docker Desktop
instead of a second daemon. The integration adds the Linux user to the `docker`
group and links `/usr/bin/docker` into the distro, so a shell that was already
open before the integration was enabled keeps its old group list and reports
`permission denied while trying to connect to the docker API at
unix:///var/run/docker.sock`; start a new shell (or run `wsl --shutdown` and
reopen) rather than adding the group by hand. Do not install a Linux Docker
Engine in WSL2. On macOS, launch Docker Desktop once after installation to
accept its terms and start the engine.

Ubuntu Server installs Docker Engine from apt (`docker.io`) with the Compose v2
and Buildx plugins (`docker-compose-v2`, `docker-buildx`). The install script
enables and starts `docker.service` and adds the login user to the `docker`
group; group membership takes effect after a new login. WSL2 is detected via
`/proc/version` and skips this branch.

OpenCode is not packaged by apt, so the Linux script uses the upstream
installer and puts the launcher in `~/.opencode/bin`, which fish already adds to
`PATH`. macOS installs it from the upstream Homebrew tap
(`anomalyco/tap/opencode-v2`), and Windows installs the official portable
`Anomaly.OpenCode` winget package.

Ubuntu packages `mosh` but not `ollama` (it ships only the `python3-ollama`
client library), so the Linux script installs Ollama with the upstream installer
at <https://ollama.com/install.sh>. That installer needs root, so it runs through
`sudo` when the script is not already root, and it needs `zstd`, which is in the
apt list. In WSL without systemd the binary is still installed; start the server
with `ollama serve`. macOS gets both from Homebrew (`mosh` and `ollama`
formulae). Windows deliberately does not install Ollama natively; use `ollama`
from the WSL2 Ubuntu distribution instead.

mosh is installed on both Ubuntu Server and WSL (the same apt package), and on
macOS. It has no native Windows build or winget package, so on Windows it is
available through the WSL2 Ubuntu distribution; run it as `wsl mosh <host>`.

### VS Code

VS Code is a desktop client, so it stays out of the apt list and is not installed
inside WSL. macOS installs the `visual-studio-code` Homebrew cask and Windows
installs `Microsoft.VisualStudioCode` with winget. In WSL, use the Windows build
with the Remote-WSL extension: the Windows installer puts `code` on the Windows
`PATH`, which WSL appends, so `code .` from the distro opens the folder on the
Windows side.

Both platforms manage the same user settings, kept once in
`dot_config/vscode/settings.json` and applied at the platform path
(`~/Library/Application Support/Code/User/settings.json` on macOS and
`%APPDATA%\Code\User\settings.json` on Windows). The settings select the
Catppuccin Mocha theme and the JetBrainsMono Nerd Font, keep LF endings, trim
trailing whitespace and turn telemetry off. The theme itself comes from the
`Catppuccin.catppuccin-vsc` extension, installed by
`run_onchange_after_57-vscode-catppuccin.sh.tmpl` on macOS and
`run_onchange_after_57-vscode-catppuccin.ps1.tmpl` on Windows when VS Code is
present; without it VS Code falls back to its default colors. Keybindings stay
unmanaged so personal bindings survive `chezmoi apply`. If an extension install
was skipped, run `code --install-extension Catppuccin.catppuccin-vsc`.

### SSH and mosh access

Windows 11 runs the built-in OpenSSH Server on the default **port 22**.
`run_onchange_after_35-windows-ssh.ps1.tmpl` installs the
`OpenSSH.Server~~~~0.0.1.0` Windows capability when needed, sets `sshd` to
start automatically, starts it, and creates a `Windows SSH (TCP 22)` inbound
firewall rule on the `Any` profile. It also sets OpenSSH's `DefaultShell`
registry value to PowerShell 7 (`pwsh.exe`) in the version-free
`%ProgramFiles%\PowerShell\7` directory, so SSH sessions start in PowerShell 7
rather than `cmd.exe`. sshd resolves that path on every connection and rejects
the account when it is gone, so the value must never point at the versioned
Store/MSIX directory under `WindowsApps` or at the `WindowsApps` execution
alias. It sets the built-in
`OpenSSH Authentication Agent` service to Automatic and starts it, so
`AddKeysToAgent yes` from `~/.ssh/config` needs a passphrase only once. The
capability install and service setup need an elevated PowerShell. Connect to
the Windows host with:

```sh
ssh <windows-user>@<windows-lan-ip>
```

WSL2 Ubuntu separately serves SSH on **port 2222**. The Linux package list
includes `openssh-server`. Mirrored networking shares the Windows host's ports,
so the Windows OpenSSH server owns 22 and `openssh-server`'s postinst cannot
start `ssh.socket` there. While `openssh-server` is not configured yet, the
package script runs apt with a temporary `/usr/sbin/policy-rc.d` that returns
101 (`invoke-rc.d` and `deb-systemd-invoke` both honor it), and repairs a
half-configured package from an earlier run with `dpkg --configure -a` before
installing anything. `run_onchange_after_45-wsl-ssh.sh.tmpl` then writes
`/etc/ssh/sshd_config.d/00-chezmoi-wsl.conf` with `Port 2222` and ensures the
socket is enabled for the next boot. Ubuntu 26.04+
starts SSH from `ssh.socket`, so the script also writes
`/etc/systemd/system/ssh.socket.d/zz-chezmoi-port.conf` and, when systemd is
running, restarts `ssh.socket` (the `zz-` prefix keeps the override after
systemd's generated `addresses.conf`). This targets Ubuntu 26.04+ and assumes
systemd socket activation. The script is a no-op on Ubuntu Server, so a server
keeps its normal SSH port. Port 2222 avoids colliding with the Windows OpenSSH
server, which normally owns port 22.

On the Windows side, `dot_wslconfig` sets `networkingMode=mirrored` so WSL2
shares the Windows host's network interfaces. It also gives WSL2
`memory=52GB`, `processors=20` and `swap=16GB` on this 64 GB / 24-thread
machine, leaving ~12 GB and 4 threads for Windows desktop apps (Chrome,
WeChat), and enables `autoMemoryReclaim=gradual` under `[experimental]` so
freed WSL2 page cache returns to Windows. WSL only reads `.wslconfig` when the
distribution starts, so run `wsl --shutdown` once after the first apply.
That restart also starts systemd, which is when the `ssh.socket` drop-in takes
effect if systemd was not running during the apply. Mirrored networking and the
Hyper-V firewall are part of the supported Windows 11 26H2+ baseline. The same
Windows script creates inbound rules for both the Windows Firewall and the
Hyper-V firewall:

- TCP 2222 for SSH;
- UDP 60000-61000 for mosh.

Both rule sets use the `Any` profile so they also work on networks classified as
Public. Creating them needs an elevated shell; a non-elevated apply warns and
skips them. Once the rules exist, other machines on the LAN can connect with:

```sh
ssh <windows-user>@<windows-lan-ip>            # Windows sshd, port 22
ssh -p 2222 <wsl-user>@<windows-lan-ip>        # WSL2 sshd, port 2222
mosh --ssh='ssh -p 2222' <wsl-user>@<windows-lan-ip>
```

Windows and WSL2 can be reached at the same LAN address because they listen on
different ports. mosh uses the WSL SSH connection on port 2222 and then switches
to its UDP port. Keep Windows on 22 and WSL on 2222; if one side is moved,
update `run_onchange_after_35-windows-ssh.ps1.tmpl`,
`run_onchange_after_45-wsl-ssh.sh.tmpl` and the firewall rules together.

### Node.js, prettier and linters

Node.js is never installed by apt, Homebrew or winget. Every platform uses
[fnm](https://github.com/Schniz/fnm): the Linux script installs it with the
upstream installer into `~/.local/share/fnm` (`--skip-shell`, so the installer
does not edit shell rc files), macOS installs `fnm` from Homebrew, and Windows
installs `Schniz.fnm` with winget. Each script then runs `fnm install --lts` and
`fnm default lts-latest`, so the current Node.js LTS is the default version.

fnm downloads Node.js from nodejs.org unless told otherwise, so every platform
points `FNM_NODE_DIST_MIRROR` at the TUNA mirror
(`https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/`), the same one the apt
and ELPA setup targets. The install scripts set it for the first install, and
fish and the PowerShell profile export it so later `fnm install <version>` runs
use it too. To bypass the mirror for one command, set the variable to
`https://nodejs.org/dist/` in that shell.

fish runs `fnm env --use-on-cd`; the PowerShell profile runs the same setup
with `--shell powershell`. That puts the default Node.js and npm on `PATH` and
switches versions automatically in directories with a `.node-version` or
`.nvmrc` file. `fnm install <version>`, `fnm use <version>` and `fnm list` work
as usual.

Prettier is installed with npm on every platform, including macOS. It is
deliberately not the Homebrew `prettier` formula, because that formula depends
on Homebrew's Node.js. On Unix the prefix is `~/.local`, which stays on `PATH`
regardless of which fnm version is active; on Windows the conventional
`%APPDATA%\npm` prefix is used and the PowerShell profile adds it to `PATH`.
AWS CDK uses the same prefixes. `shfmt` and `shellcheck` come from apt,
Homebrew and winget; they are the linters used by `scripts/check.sh`.

### Optional daily-use apps

Every platform can also install a personal set of optional applications. They
are opt-in because not every machine wants them: `chezmoi init` asks once and
defaults to no, and the answer is stored as `installOptionalApps` in
`~/.config/chezmoi/chezmoi.toml`. At the
`Install optional apps ... [y/N]` prompt, enter `y` (or `yes`/`true`) to
install the list, or `n` (or `no`/`false`, or just Enter) to skip it.

- Linux (uv + upstream installers): `deno`, `yt-dlp`.
- macOS (Homebrew formulae and casks): `deno`, `yt-dlp`, plus the
  desktop casks `1password`, `google-chrome`, `flclash`, `notion`,
  `onlyoffice`, `iina`, `wechat`, `neteasemusic`, `openvpn-connect`,
  `windows-app`.
- Windows (winget): `DenoLand.Deno`, `yt-dlp.yt-dlp`, plus the
  desktop packages `AgileBits.1Password`, `Flow-Launcher.Flow-Launcher`,
  `Google.Chrome.EXE`, `chen08209.FlClash`, `Notion.Notion`,
  `ONLYOFFICE.DesktopEditors`, `Daum.PotPlayer`, `SumatraPDF.SumatraPDF`,
  `Tencent.WeChat.Universal`, `NetEase.CloudMusic`.

`ffmpeg`/`ffprobe` are mandatory development tools, installed by the main
package lists: Ubuntu and macOS use the apt/Homebrew `ffmpeg` package, and
Windows uses `Gyan.FFmpeg`, the official Gyan.dev Windows build linked from
`ffmpeg.org`, not yt-dlp's `yt-dlp.FFmpeg` distribution. Both packages put
`ffmpeg.exe` and `ffprobe.exe` on `PATH`, so an existing machine that installed
the old package should run `winget uninstall yt-dlp.FFmpeg` once (the install
script warns while it is still present).

`yt-dlp` gets its strongly recommended dependencies on every platform:
`ffmpeg`/`ffprobe` from the lists above, `yt-dlp-ejs` (bundled by the Homebrew
formula and the official Windows executable, and installed through uv's
`default` extra on Linux) and Deno as the JavaScript runtime. The managed
`~/.config/yt-dlp/config` selects Deno, allows `ejs:npm` remote components and
keeps a per-directory `archive.txt` download archive; XDG config is used on
Windows too because the profile sets `XDG_CONFIG_HOME`.

The macOS `flclash` cask is published in the `chen08209/tap` tap rather than
homebrew-cask, so the optional script taps it and installs it separately from
the other casks. Homebrew 7 refuses to load casks from third-party taps until
they are trusted, so the script runs `brew trust --cask chen08209/tap/flclash`
before the install.

The optional lists are deliberately disjoint from the mandatory package lists:
do not add a package to both stages. The main install scripts own development
tools and shared CLI utilities; the optional scripts own personal applications
(and Linux's optional list stays limited to CLI tools rather than desktop GUI
apps).

To enable it on an existing machine, add `installOptionalApps = true` under
`[data]` in `~/.config/chezmoi/chezmoi.toml` and run `chezmoi apply`; set it to
false to stop managing the list. `run_onchange_after_50-optional-apps.*` only
runs when the value is true. The WeChat DevTools and Postman packages are
development tools and are installed unconditionally on macOS and Windows; Comfy
Desktop is installed unconditionally on Windows.

## Ubuntu mirror (TUNA)

Ubuntu and WSL2 use the Tsinghua TUNA mirror
(<https://mirrors.tuna.tsinghua.edu.cn/help/ubuntu/>) for apt, including the
security suite. `run_onchange_before_05-ubuntu-mirror.sh.tmpl` rewrites the
deb822 source file before the package script runs, so every `apt-get update`
and install in the bootstrap is fast.

The repo targets the current Ubuntu LTS (26.04+), which uses
`/etc/apt/sources.list.d/ubuntu.sources`; the script creates that file if it is
missing:

- `arm64` uses the `ubuntu-ports` mirror; other architectures keep the
  existing sources.
- The original file is backed up once as `ubuntu.sources.orig`, and
  third-party repositories in other files are untouched.
- No legacy `/etc/apt/sources.list` is written.

TUNA may lag behind the official security archive by a few minutes; switch the
security suite back to `http://security.ubuntu.com/ubuntu` in the script if a
production machine needs immediate security updates.

## PyPI, Homebrew and npm mirrors

The package managers that apt does not drive use mirrors too.
`PACKAGE-MANAGER-MIRRORS.md` records how each ecosystem keeps a mirror out of
its lockfile, including the uv proxy-index setup now in use.

- **uv / PyPI** — `dot_config/uv/uv.toml` (Unix) declares the canonical `pypi`
  index plus a TUNA `[[proxy-index]]`, enabled with
  `preview-features = ["proxy-index"]`. Local uv resolves and downloads through
  `https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple` and
  `/pypi/web/packages`, while `uv.lock` records `pypi.org` and
  `files.pythonhosted.org`. CI and machines without this user-level file use
  PyPI directly, so the same lock installs everywhere. On Windows,
  `AppData/Roaming/uv/uv.toml` (because uv ignores XDG there) uses a plain
  default `[[index]]` pointing at TUNA's `/pypi/web/simple` instead: ComfyUI's
  installer cannot parse the preview `proxy-index` fields. Do not add
  `preview-features` or `[[proxy-index]]` to the Windows file. This covers `uv
  tool install` (ruff, yt-dlp) and `uv pip`. Drop `preview-features` from the
  Unix file once proxy indexes are stable. The Linux branch of the package
  script still exports
  `UV_DEFAULT_INDEX` for the `ruff` install, because
  `run_onchange_before_` scripts run before the config file is applied; CI
  keeps the canonical index.
- **Homebrew** — the macOS branch exports `HOMEBREW_API_DOMAIN`
  (`https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api`) and
  `HOMEBREW_BOTTLE_DOMAIN`
  (`https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles`), and the macOS fish
  block sets them for interactive shells. Formula metadata and bottles
  therefore come from TUNA instead of GitHub.
- **npm** — TUNA no longer mirrors npm, so local `npm install` uses npmmirror
  (Alibaba) with `npm_config_registry=https://registry.npmmirror.com/`. fish
  and the PowerShell profile set it only when `CI` is unset or false, and the
  install scripts use the same guard; CI keeps `registry.npmjs.org`. Both
  profiles also export `npm_config_omit_lockfile_registry_resolved=true`, so a
  locally written `package-lock.json` has no `resolved` mirror URLs and CI can
  install it from the canonical registry. The registry remains an environment
  variable rather than a managed `~/.npmrc` so npm's own `allow-scripts`
  allowlist (which `@opencode/cli` needs) survives; override it per command
  with `--registry=https://registry.npmjs.org/`.
- **Node.js** — covered in [Node.js, prettier and linters](#nodejs-prettier-and-linters).

## Git, SSH and shared developer configs

`dot_gitconfig.tmpl` is the single Git config on every platform. Besides the
usual rebase/prune/auto-setup-remote defaults it configures:

- `delta` as the pager and `interactive.diffFilter`, with a `less` fallback and
  the Catppuccin Mocha syntax theme;
- the LFS clean/smudge/process filters directly, so `git lfs` works in every
  clone without running `git lfs install` (which would be undone by the next
  `chezmoi apply`);
- `core.autocrlf=false` on Unix and `input` on Windows, plus `longpaths=true` on
  Windows, so cross-platform checkouts stay LF;
- `diff.algorithm=histogram`, `colorMoved=zebra`, `merge.conflictstyle=zdiff3`,
  `rerere`, `rebase.autoStash`, `column.ui=auto`, and short aliases such as
  `git undo`, `git wip`, `git root` and `git uncommit`.

`dot_gitignore_global` and `dot_config/git/attributes` are wired through
`core.excludesFile` and `core.attributesFile`. The ignore list covers the usual
OS/editor/Python/Node/infra artifacts (including `cdk.out/` and
`.terraform/`); the attributes file keeps working trees LF and marks common
binary formats.

`dot_ssh/config.tmpl` applies a small, host-independent client policy:

- `AddKeysToAgent yes`, keepalives for NAT/VPN sessions, and hashed known hosts;
- connection reuse (`ControlMaster auto`, `ControlPath ~/.ssh/control-%C`,
  `ControlPersist 10m`) on Unix, where OpenSSH supports it;
- `Host github.com` with `User git`, so `ssh github.com` works without a URL.

Machine-specific hosts, jump hosts and keys belong in `~/.ssh/config.d/*.conf`,
which is included first and is deliberately unmanaged.

### bat, eza, ripgrep, gh and lazygit

These tools otherwise look in a platform-specific directory. The managed fish
and PowerShell environments set one path for all three operating systems, so
each tool has a single config file:

| Tool | Environment variable | Managed file |
|---|---|---|
| bat | `BAT_CONFIG_PATH` | `dot_config/bat/config` (Catppuccin Mocha, line numbers) |
| eza | `EZA_CONFIG_DIR` | `dot_config/eza/theme.yml` (Catppuccin Mocha, mauve accent) |
| ripgrep | `RIPGREP_CONFIG_PATH` | `dot_config/ripgrep/config` (smart case, hidden, build-dir ignores) |
| GitHub CLI | `GH_CONFIG_DIR` | `dot_config/gh/config.yml` (SSH protocol, `gh pc/pv/co` aliases) |
| lazygit | `LG_CONFIG_FILE` | `dot_config/lazygit/config.yml` (Catppuccin theme, Nerd Font v3) |

yazi is not in that table because Unix already reads `~/.config/yazi`; the
PowerShell profile sets `YAZI_CONFIG_HOME` for the same directory on Windows and
points `YAZI_FILE_ONE` at Git for Windows' `file.exe`, which yazi requires to
detect file types there. It also adds `C:\Program Files\7-Zip` to `PATH`, because
yazi's archive preview spawns `7zz` or `7z` and the 7-Zip installer leaves that
directory off `PATH`.

bat pages through `less`, which Windows does not ship: the Git for Windows
installer adds only `Git\cmd` to `PATH`, so `less.exe` in `Git\usr\bin` is not
found and bat warns `Pager 'less' not found, outputting to stdout instead`. The
profile therefore appends that directory to `PATH` when it exists — appended, so
every earlier entry still wins and the MSYS `find`/`sort`/`curl` cannot shadow
the Windows or coreutils ones — and sets `PAGER=less` only when `less` actually
resolves, which also restores paging for delta, `gh` and an interactive `less`.

Authentication stays out of the repo: `gh auth login` writes
`~/.config/gh/hosts.yml`, which chezmoi does not manage.

### Catppuccin Mocha everywhere

Every command-line tool that has an official Catppuccin port uses the Mocha
flavor with the mauve accent, so prompts, diffs, syntax highlighting and TUIs
share one palette:

| Tool | Managed configuration |
|---|---|
| bat | `dot_config/bat/config`; Linux also gets `dot_config/bat/themes/Catppuccin Mocha.tmTheme` because Ubuntu 26.04 ships bat 0.25 |
| btop | `dot_config/btop/btop.conf` plus `dot_config/btop/themes/catppuccin_mocha.theme` |
| delta | `dot_config/delta/themes/catppuccin.gitconfig`, included from `dot_gitconfig.tmpl` with `features = catppuccin-mocha` |
| eza | `dot_config/eza/theme.yml`, found through `EZA_CONFIG_DIR` |
| fish | `dot_config/fish/themes/catppuccin-mocha.theme`, selected with `fish_config theme choose` |
| fzf | `FZF_DEFAULT_OPTS`, identical in fish and the PowerShell profile |
| lazygit | `dot_config/lazygit/config.yml` |
| Neovim | `dot_config/nvim/init.lua` installs the official `catppuccin/nvim` with `vim.pack.add` and selects `flavour = "mocha"` (Neovim 0.12+; 0.11 has no `vim.pack` and keeps default colors) |
| OpenCode | `dot_config/opencode/cli.json` (built-in `catppuccin` theme; CLI settings, not `opencode.json`) |
| PowerShell | `Documents/PowerShell/Modules/Catppuccin` (vendored port) supplies the PSReadLine and `$PSStyle` colors |
| Spacemacs | `dot_spacemacs` (`catppuccin-theme` from MELPA with `catppuccin-flavor` set to `mocha`) |
| Starship | `dot_config/starship.toml` (`catppuccin_mocha` palette) |
| tmux | `dot_config/tmux/tmux.conf` plus the cloned `catppuccin/tmux` plugin |
| VS Code | `dot_config/vscode/settings.json`, included by the macOS and Windows user settings; `run_onchange_after_57-vscode-catppuccin.*` installs the extension |
| yazi | `dot_config/yazi/theme.toml` (catppuccin/yazi, mauve accent) plus `dot_config/yazi/Catppuccin-mocha.tmTheme` for preview syntax highlighting; the Windows profile points `YAZI_CONFIG_HOME` at it |
| Zellij | `dot_config/zellij/config.kdl.tmpl` (built-in theme) |

The bat theme, btop theme, delta gitconfig, eza YAML, fish theme, PowerShell
module and the yazi/bat `.tmTheme` files are copied verbatim from the upstream
Catppuccin ports. `htop` has no Catppuccin port, so it keeps its own colors.

The editors use the same palette where the platform allows it. Neovim loads the
official `catppuccin/nvim` port through Neovim 0.12's built-in plugin manager:
`init.lua` calls
`vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })`,
which clones the plugin into `stdpath("data")/site/pack/core/opt/catppuccin` on
the first start and reuses that checkout afterwards. The call passes
`confirm = false` so startup never blocks on the install prompt, and a failure
(git or network unavailable) leaves Neovim's default colors instead of breaking
startup. `vim.pack` also keeps `~/.config/nvim/nvim-pack-lock.json`, which
records the installed revision; it is machine state and stays unmanaged.
Neovim 0.11 has no `vim.pack`, and Ubuntu 26.04 still packages 0.11.6, so on
Linux Neovim deliberately keeps its default colors until the distro ships 0.12;
macOS (Homebrew) and Windows (winget) run 0.12 and get the theme. Spacemacs uses
the official `catppuccin-theme` package on every OS, installed from MELPA like
the other layers, with `catppuccin-flavor` pinned to `mocha` in
`dotspacemacs/user-init`.

### Editor and login polish

`.editorconfig` is the repository style and the source for
`dot_editorconfig.tmpl`, which is managed as `~/.editorconfig`. Because the
target keeps `root = true`, it applies only when a project does not ship its own
file. It sets UTF-8, LF, a final newline, trimmed trailing whitespace, 4-space
defaults, 2-space JS/TS/JSON/YAML/Lua, tabs for Go and Makefiles, Python 4/100,
and keeps Markdown trailing spaces.

`empty_dot_hushlogin` creates an empty `~/.hushlogin`, which suppresses the
"Last login" banner on macOS and Ubuntu. The shell greeting is already empty.

## Repository layout

```text
.
├── .chezmoi.toml.tmpl                  # machine data + prompts (sourceDir, name, email, optional apps, OS flags)
├── .chezmoiignore                      # OS-specific and repo-only targets
├── .editorconfig                       # repo style; included by dot_editorconfig.tmpl
├── dot_editorconfig.tmpl               # managed ~/.editorconfig
├── .gitattributes                      # line-ending rules
├── .shellcheckrc                       # shellcheck target shell
├── bootstrap.sh.tmpl / bootstrap.ps1.tmpl   # one-command entry point sources
├── bootstrap.sh / bootstrap.ps1             # generated standalone entry points
├── scripts/
│   ├── check.sh                             # render + lint everything locally or in CI
│   ├── render-bootstrap.sh                  # regenerate bootstrap.sh/bootstrap.ps1
│   └── lib/                                 # shared shell/PowerShell fragments
├── .github/
│   ├── dependabot.yml                  # keep Actions current
│   └── workflows/ci.yml                # Linux + macOS + Windows check job
├── dot_gitconfig.tmpl                  # single Git config for all OSes (delta, LFS, aliases)
├── dot_gitignore_global                # global excludes
├── empty_dot_hushlogin                 # empty ~/.hushlogin (suppresses the banner)
├── dot_ssh/config.tmpl                 # SSH keepalive, agent, multiplexing
├── dot_wslconfig                       # Windows-only WSL2 networking and resources
├── dot_spacemacs                       # Spacemacs develop dotfile + TUNA ELPA + Catppuccin Mocha
├── dot_config/
│   ├── bat/
│   │   ├── config                      # shared bat config (BAT_CONFIG_PATH)
│   │   └── themes/Catppuccin Mocha.tmTheme  # Linux-only: bat 0.25 lacks it
│   ├── btop/
│   │   ├── btop.conf                   # generated defaults + catppuccin_mocha
│   │   └── themes/catppuccin_mocha.theme
│   ├── delta/themes/catppuccin.gitconfig  # delta feature for all OSes
│   ├── eza/theme.yml                   # eza theme (EZA_CONFIG_DIR)
│   ├── fish/
│   │   ├── config.fish.tmpl            # single fish config for Ubuntu + macOS
│   │   └── themes/catppuccin-mocha.theme
│   ├── gh/config.yml                   # shared gh config (GH_CONFIG_DIR)
│   ├── git/attributes                  # global Git attributes
│   ├── lazygit/config.yml              # shared lazygit config (LG_CONFIG_FILE)
│   ├── opencode/cli.json               # OpenCode Catppuccin theme
│   ├── ripgrep/config                  # shared rg config (RIPGREP_CONFIG_PATH)
│   ├── starship.toml                   # catppuccin-powerline preset + uv python_binary
│   ├── tmux/tmux.conf                  # catppuccin/tmux plugin
│   ├── zellij/config.kdl.tmpl          # shared; Windows uses ZELLIJ_CONFIG_DIR
│   ├── nvim/init.lua                   # core config + catppuccin/nvim via vim.pack
│   ├── yt-dlp/config                   # optional yt-dlp/Deno/archive settings
│   ├── uv/uv.toml                      # TUNA proxy index for uv (Unix)
│   ├── vscode/settings.json            # shared VS Code user settings
│   ├── yazi/
│   │   ├── theme.toml                  # catppuccin/yazi Mocha (mauve accent)
│   │   └── Catppuccin-mocha.tmTheme    # preview syntax highlighting
│   ├── wezterm/wezterm.lua             # WezTerm (alternative), WSL2 Ubuntu only
│   └── ghostty/config.ghostty          # macOS terminal
├── AppData/
│   ├── Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/
│   │   └── LocalState/settings.json    # Windows Terminal, Catppuccin Mocha
│   ├── Roaming/Code/User/settings.json.tmpl   # VS Code user settings (Windows)
│   └── Roaming/uv/uv.toml              # TUNA index for uv (Windows, no proxy-index)
├── Library/Application Support/Code/User/
│   └── settings.json.tmpl              # VS Code user settings (macOS)
├── Documents/
│   ├── PowerShell/
│   │   ├── Microsoft.PowerShell_profile.ps1.tmpl   # PowerShell 7
│   │   └── Modules/Catppuccin/                     # vendored catppuccin/powershell
│   └── WindowsPowerShell/
│       └── Microsoft.PowerShell_profile.ps1        # PS 5.1 shim
├── run_onchange_before_05-ubuntu-mirror.sh.tmpl       # TUNA apt mirror
├── run_onchange_before_10-install-packages.sh.tmpl    # apt + Homebrew
├── run_onchange_before_10-install-packages.ps1.tmpl   # winget
├── run_onchange_after_20-default-shell.sh.tmpl        # chsh to fish
├── run_onchange_after_20-macos-defaults.sh.tmpl       # .DS_Store off NAS/USB
├── run_onchange_after_30-spacemacs.sh.tmpl            # clone Spacemacs (Unix)
├── run_onchange_after_30-spacemacs.ps1.tmpl           # clone Spacemacs (Windows)
├── run_onchange_after_35-windows-ssh.ps1.tmpl         # Windows OpenSSH on 22, pwsh 7
├── run_onchange_after_40-wsl.ps1.tmpl                 # WSL2 + Ubuntu + firewall
├── run_onchange_after_42-docker-desktop.ps1.tmpl      # Docker Desktop + WSL integration
├── run_onchange_after_45-wsl-ssh.sh.tmpl              # WSL2 sshd on port 2222
├── run_onchange_after_50-optional-apps.sh.tmpl        # optional macOS apps
├── run_onchange_after_50-optional-apps-linux.sh.tmpl  # optional Linux CLI apps
├── run_onchange_after_50-optional-apps.ps1.tmpl       # optional Windows apps
├── run_onchange_after_55-bat-theme.sh.tmpl            # Catppuccin theme for Ubuntu's bat
├── run_onchange_after_56-tmux-catppuccin.sh.tmpl      # clone the Catppuccin tmux plugin
├── run_onchange_after_57-vscode-catppuccin.sh.tmpl    # Catppuccin VS Code extension (macOS)
├── run_onchange_after_57-vscode-catppuccin.ps1.tmpl   # Catppuccin VS Code extension (Windows)
└── run_onchange_after_60-opencode-port.sh.tmpl        # pin OpenCode's WSL service port
```

## How the scripts work

The installers are `run_onchange_` scripts: chezmoi hashes the rendered content
and re-runs a script only when it changes. Add a package to a list, run
`chezmoi apply`, and it installs just that package (all scripts are
idempotent).

Individual downloads stay best-effort so one failure does not block the rest of
the list. The tools with no distro package (Node.js from fnm, prettier, AWS CDK)
and `git-lfs` are verified at the end of the package script, though: when one
is still missing the script exits non-zero, `chezmoi apply` reports the error,
and chezmoi re-runs the script on the next apply instead of recording a partial
install as done. A failed apt or Homebrew batch is retried one package at a
time, so a single unavailable package does not hide the rest.

The scripts are templates too. On the wrong OS a script renders to whitespace,
and chezmoi skips whitespace-only scripts entirely. That is why a `.ps1`
script is safe in the same repo as Linux/macOS `.sh` scripts.

Shared POSIX shell and PowerShell helpers live in `scripts/lib/` and are inlined
with chezmoi's `include` function, so each rendered script stays self-contained
while the source has one copy. `bootstrap.sh` and `bootstrap.ps1` are generated
from their `.tmpl` sources by `scripts/render-bootstrap.sh`; that keeps them
standalone at runtime while sharing the same helpers. Edit the templates or the
libraries, then run the renderer and `scripts/check.sh`.

To force every `run_onchange_` script to run again, delete its entry from
chezmoi's state. Script hashes are stored in `entryState` (the old
`--bucket=scriptState` is no longer used by current chezmoi):

```sh
chezmoi state dump   # script entries have "type": "script"
chezmoi state delete --bucket=entryState --key="$HOME/10-install-packages.sh"
chezmoi apply
```

### Static checks

`scripts/check.sh` renders every template into a temporary directory with a
scratch chezmoi config, then validates the output:

- `sh -n`, `shellcheck` and `shfmt` for shell scripts;
- `fish -n` for the fish config;
- the PowerShell parser for `.ps1` files, including the Windows branches of
  `.ps1.tmpl` files (the Go template wrapper is stripped and includes expanded);
- JSON, TOML, YAML and Lua parsing for the configs, `git config` for the
  rendered Git config, `ssh -G -F` for the SSH config, and Emacs `check-parens`
  for `dot_spacemacs`;
- a sync check that fails when `bootstrap.sh` or `bootstrap.ps1` differs from
  its rendered template;
- a line-ending check that fails when the Git index or working tree contains
  CRLF (the repository is LF-only; this is what broke `.shellcheckrc` on a
  Windows checkout).

Missing optional tools are skipped, so the script is useful on a fresh machine.
It looks for `python3` and then `python`, and ignores the broken Microsoft Store
execution aliases; on Windows without a real Python, the JSON check falls back
to `ConvertFrom-Json`. `.github/workflows/ci.yml` runs the checks on Linux,
macOS and Windows (Git Bash) with the tools installed, and runs `actionlint` on
the workflow itself on Linux. Dependabot keeps the Actions current. Run the
checks before committing a change:

```sh
sh scripts/check.sh
```

After editing `bootstrap.sh.tmpl`, `bootstrap.ps1.tmpl`, or anything under
`scripts/lib/`, regenerate the standalone entry points and commit both files:

```sh
./scripts/render-bootstrap.sh
```

### Adding an application

1. Add the package name to the relevant list in
   `run_onchange_before_10-install-packages.sh.tmpl` (apt and Homebrew lists)
   and/or `run_onchange_before_10-install-packages.ps1.tmpl` (winget ID).
   Personal daily-use applications belong in
   `run_onchange_after_50-optional-apps.sh.tmpl` (Homebrew),
   `run_onchange_after_50-optional-apps-linux.sh.tmpl` (Linux CLI tools) or
   `run_onchange_after_50-optional-apps.ps1.tmpl` (winget); those scripts only
   run when `installOptionalApps` is true.
2. Run `chezmoi apply`.
3. Commit and push.

### Adding a dotfile

```sh
chezmoi add ~/.config/some-tool/config.toml
# or, if it needs templating:
chezmoi add --template ~/.config/some-tool/config.toml
```

Single files are preferred. Use `dot_config/tool/config.toml` directly; add
`.tmpl` only if the file needs OS or machine values. Use
`dot_config/tool/config.$(OS).toml`-style separate files only when formats
genuinely differ.

## fish configuration

`dot_config/fish/config.fish.tmpl` is the only managed fish config;
`dot_config/fish/themes/catppuccin-mocha.theme` is the managed theme. It:

- adds `~/.local/bin`, `~/.cargo/bin`, `~/.opencode/bin` and `~/.deno/bin`,
  plus `~/.local/share/fnm` on Linux and `/usr/lib/wsl/lib` on WSL2 (for
  `nvidia-smi`), to `PATH`;
- loads Homebrew's `shellenv` on macOS only, disables Homebrew analytics and
  env hints, and points Homebrew at the TUNA API/bottle mirrors;
- initializes fnm (`fnm env --use-on-cd`) when it is installed;
- selects the Catppuccin Mocha theme for fish itself and sets the Catppuccin
  `FZF_DEFAULT_OPTS`;
- exports `BAT_CONFIG_PATH`, `EZA_CONFIG_DIR`, `RIPGREP_CONFIG_PATH`,
  `GH_CONFIG_DIR`, `LG_CONFIG_FILE` and `DO_NOT_TRACK`;
- defines `fd`/`bat` wrappers for Ubuntu's `fdfind`/`batcat` names as a
  fallback for machines that predate the `~/.local/bin` links;
- defines `mkcd` and `reload`;
- initializes Starship, zoxide, fzf and direnv;
- adds guarded abbreviations (`ls` → `eza`, `cat` → `bat`, `vi` → `nvim`,
  `e` → `emacs -nw`, `zj` → zellij, `o` → opencode, `gco`/`gsw`/`grb`/`gaa`/
  `gpush`/`gpull` for Git, …);
- sources `~/.config/fish/local.fish` if it exists for machine-local tweaks.

The PowerShell 7 profile defines the same aliases and abbreviations as the fish
config, so the two shells stay consistent across platforms. It also exports the
same shared config paths, hooks direnv, and maps Ctrl+R/Ctrl+T to fzf history
and file pickers when fzf is installed. The 5.1 shim inherits everything by
dot-sourcing that profile. Because Windows OpenSSH ships `ssh` and `ssh-keygen`
but not Linux's `ssh-copy-id` script, the profile provides an `ssh-copy-id`
function with the same flags; PowerShell is case-insensitive, so Linux's `-F`
is spelled `-SshConfig`.

`run_onchange_after_20-default-shell.sh.tmpl` adds the fish path to
`/etc/shells` when needed and runs `chsh`. Log out and back in (or run
`exec fish`) when it finishes.

The Starship config is the `catppuccin-powerline` preset, so the prompt uses
Nerd Font glyphs and powerline separators. Install `JetBrainsMono Nerd Font`
on the machine that renders the terminal (the Windows and macOS package scripts
do this automatically); the managed WezTerm and Ghostty configs already select
it. If you only have a bare TTY or a terminal without a Nerd Font, regenerate
the file with a fallback preset instead:

```sh
starship preset no-nerd-font -o dot_config/starship.toml
```

To pick up preset changes after a Starship upgrade:

```sh
starship preset catppuccin-powerline -o dot_config/starship.toml
```

Regenerating drops the one local override in the file: the `[python]` table sets
`python_binary` to
`[['uv', 'run', '--no-python-downloads', '--no-project', 'python'], 'python3', 'python']`
so the prompt shows the interpreter uv resolves for the current directory and
still works where uv is not on `PATH`. Re-add it after regenerating.

## Terminals

### Windows: Windows Terminal

`AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`
is applied to the packaged Windows Terminal settings file. It:

- makes PowerShell 7 the `defaultProfile` (profile GUID
  `{574e775e-4f2a-5b96-ac1e-a2962a402336}`, the `Windows.Terminal.PowershellCore`
  source);
- adds an Ubuntu profile that runs `wsl.exe -d Ubuntu --cd ~`, and disables the
  generated WSL/Azure/Visual Studio profile sources so the profile list stays
  deterministic;
- matches the managed WezTerm font and palette: Catppuccin Mocha, JetBrainsMono
  Nerd Font medium at 12 pt, a deliberately taller 1.5 cell height, no Acrylic
  and 100% opacity (the blur looked bad), a hidden tab row when only one tab is
  open, 100k-line scrollback and a 160x44 initial window;
- embeds the `Catppuccin Mocha` color scheme and terminal theme copied verbatim
  from <https://github.com/catppuccin/windows-terminal> (`mocha.json` and
  `mochaTheme.json`).

Windows Terminal reads the file at startup; use Ctrl+Shift+Comma to open the
JSON file, or restart the app, after `chezmoi apply` changes it. The path is
under `%LOCALAPPDATA%` and is unaffected by a redirected `Documents` folder.

### Windows: WezTerm (WSL-only)

`dot_config/wezterm/wezterm.lua` is applied to
`~/.config/wezterm/wezterm.lua`. It sets `WSL:Ubuntu` as the default domain and
defines no PowerShell or cmd launch-menu entry. If `wsl --list --quiet` reports
another name (for example `Ubuntu-24.04`), change `distribution` in the config.

The config uses the WebGpu front end, the high-performance GPU preference, a
120 fps cap and a 100k-line scrollback, sized for a 2K display at 100% scaling.
The window is fully opaque: `win32_system_backdrop` and
`window_background_opacity` are deliberately not set because the Acrylic/Mica
backdrop path has driver compatibility problems with NVIDIA GPUs on Windows.
WezTerm checks `~/.config/wezterm/wezterm.lua` before `~/.wezterm.lua`, so an
old unmanaged `~/.wezterm.lua` is ignored and can be deleted.

### macOS: Ghostty

Homebrew installs the `ghostty` cask, and `dot_config/ghostty/config.ghostty` is
applied to `~/.config/ghostty/config.ghostty`. Ghostty 1.2.3+ prefers that name;
`config` is only the pre-1.2.3 fallback, and Ghostty loads it afterwards. It
uses the same JetBrainsMono Nerd Font Medium and Catppuccin
Mocha as WezTerm, with slightly taller cells and matching text padding, but
14 pt (larger than WezTerm's 12 pt, which is sized for the 2K
Windows screen) and 92% opacity with a blurred background where WezTerm stays
opaque. Window chrome, initial window size and macOS window behavior are left
to Ghostty instead of imitating WezTerm's Windows-oriented decoration. It uses
fish shell integration; the next section covers the remote terminfo requirement.
Only the left Option key acts as
Alt, and Alt+Left/Right are unbound so the shell gets them for word-wise
movement. Reload from inside Ghostty with Cmd+Shift+Comma;
`ghostty +list-themes` and `ghostty +list-fonts` show the names available on the
machine.

### Remote hosts and `xterm-ghostty` terminfo

Ghostty sets `TERM=xterm-ghostty`, so every remote host needs that entry in its
terminfo database. `ssh-terminfo` installs it with `tic` on the remote and
`ssh-env` rewrites `TERM` to `xterm-256color` when that fails; both live in the
shell integration, so they only apply to `ssh` started from a shell that loaded
it. When neither takes effect, tmux reports
`missing or unsuitable terminal: xterm-ghostty`, and curses programs and
readline lose Delete and the arrow keys because they fall back to
dumb-terminal behaviour.

The steps below cover any host where the automatic install cannot work; the
Synology NAS is the current example.

**SOP: `missing or unsuitable terminal: xterm-ghostty`**

1. **Check the wrapper is active.** In the Ghostty tab that runs `ssh`,
   `type ssh` must print `ssh is a function`. A path means the shell predates
   the managed `shell-integration-features`: run `chezmoi apply` and open a new
   tab.
2. **Reconnect and read the first line.** `Setting up xterm-ghostty terminfo on
   <user>@<host>...` with no warning means Ghostty installed it; skip to step 5.
   `Warning: failed to install terminfo: InstallFailed` means the remote has no
   usable `tic` in the ssh `PATH`; continue.
3. **Check how the remote resolves terminfo.**

   ```sh
   ssh <remote-host> 'echo TERM=$TERM; echo TERMINFO=${TERMINFO-unset}; command -v tic'
   ```

   A set `TERMINFO` wins over `~/.terminfo` and `TERMINFO_DIRS` for both ncurses
   and tmux, so install into that directory (normally `/usr/share/terminfo`).
   If it is unset and `tic` exists, the automatic install in step 2 only needs a
   usable `PATH`; otherwise install by hand as in step 4.
4. **Install the compiled entry system-wide.** No `tic` is needed. Stream the
   file rather than using `scp`, which fails on hosts without an SFTP service
   (Synology DSM). Substitute the directory from step 3 if it is not
   `/usr/share/terminfo`:

   ```sh
   ssh <remote-host> 'cat > /tmp/xterm-ghostty' \
     < /Applications/Ghostty.app/Contents/Resources/terminfo/78/xterm-ghostty
   ssh -t <remote-host> 'sudo install -D -m 644 -o root -g root \
     /tmp/xterm-ghostty /usr/share/terminfo/x/xterm-ghostty'
   ```

5. **Verify from a login shell with no overrides.** `clear` and `toe` exercise
   the remote's ncurses, and tmux starts in it:

   ```sh
   env -u TERMINFO -u TERMINFO_DIRS TERM=xterm-ghostty bash -l -c '
     clear && echo clear ok
     toe -a | grep -i ghostty   # DSM: /var/packages/synocli-net/target/bin/toe
     tmux new -d -s t && tmux kill-server && echo tmux ok'
   ```

6. **Cache the host.** Ghostty retries the impossible install on every
   connection until the host is cached, and each retry forces the
   `xterm-256color` fallback. The cache key is the `user@host` (plus `:port`
   when not 22) that Ghostty prints, not the ssh alias:

   ```sh
   ghostty +ssh-cache --add=<remote-user>@<remote-ip>
   ghostty +ssh-cache              # list entries and their age
   ```

`<remote-host>`, `<remote-user>` and `<remote-ip>` stand in for the ssh alias,
the account and the address; the real values stay out of this repository and
belong in `~/.ssh/config.d/`, which chezmoi does not manage.

**Example: the Synology NAS**

DSM ships no `tic` or `infocmp`; the `synocli-net` copies are under
`/var/packages/synocli-net/target/bin`, which is not in the `PATH` an ssh
command sees. Even a working `tic` would not help: Ghostty installs into
`~/.terminfo`, and DSM's `/etc/profile` exports
`TERMINFO=/usr/share/terminfo`, which overrides `~/.terminfo` and
`TERMINFO_DIRS` in ncurses and in tmux. `synocli-net`'s tmux links its own
ncurses 6.6 with a compiled default of
`/var/packages/synocli-net/target/share/terminfo`, but it still finds
`/usr/share/terminfo`, so one copy covers both. `/lib/terminfo` and
`/usr/lib/terminfo` are symlinks to `/usr/share/terminfo`, and its tmux reports
`screen` inside because DSM has no `tmux-256color`. The NAS account is in the
DSM `administrators` group, so `sudo` works with its own password.

**Maintenance**

- An update that resets `/usr` (a DSM upgrade does) removes the entry: re-run
  step 4.
- A Ghostty upgrade can change the bundled entry: re-copy it with step 4. The
  cache entry stays valid, because the host still has a terminfo entry.
- Do not leave a `~/.terminfo` copy or a `TERMINFO_DIRS` line behind as a
  "backup": a host that sets `TERMINFO` makes both invisible to every program,
  which is what made the original diagnosis confusing.

### macOS: NAS and USB metadata

`run_onchange_after_20-macos-defaults.sh.tmpl` sets the per-user
`com.apple.desktopservices` keys `DSDontWriteNetworkStores` and
`DSDontWriteUSBStores`, so Finder stops writing `.DS_Store` files on network
shares (SMB/AFP/NAS) and removable media (USB drives, SD cards). The script
restarts Finder only when it changes a value; otherwise it is a no-op.

These settings are preventive: existing `.DS_Store` and AppleDouble `._*` files
stay until removed. To clean a mounted volume:

```sh
find /Volumes/<name> \( -name .DS_Store -o -name '._*' \) -delete
```

AppleDouble `._*` files can still be produced by command-line copies to
FAT/exFAT media; use `ditto --norsrc --noextattr` or `rsync --exclude='._*'`
when that matters.

## Windows notes

- Run `bootstrap.ps1` on Windows itself, not inside WSL, so winget apps and the
  PowerShell profile are applied. If your winget policy requires machine-wide
  installs, run it from an elevated PowerShell; user-scope installs work from a
  normal window. The Windows OpenSSH Server capability, service and firewall
  rule also need an elevated window.
- The PowerShell 7 profile template is
  `Documents/PowerShell/Microsoft.PowerShell_profile.ps1.tmpl`. Windows
  PowerShell 5.1 uses a different path, so
  `Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1` is a tiny shim
  that dot-sources the PS7 profile. The shim checks both the shell's `Documents`
  folder and `%USERPROFILE%\Documents`, so a OneDrive redirect still works.
- The profile sets `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME` and
  `XDG_CACHE_HOME` to Unix-style locations under your home directory. This lets
  Neovim, Starship, Zellij and WezTerm use the same managed config files as
  Linux/macOS instead of duplicating them in `%LOCALAPPDATA%`. Zellij ignores
  `XDG_CONFIG_HOME` on Windows, so the profile also sets `ZELLIJ_CONFIG_DIR`.
  yazi reads `%APPDATA%\yazi\config`, so it gets `YAZI_CONFIG_HOME` pointed at
  `~/.config/yazi`; the profile also sets `YAZI_FILE_ONE` to Git for Windows'
  `usr\bin\file.exe`, the only supported `file(1)` provider for yazi there, and
  adds `C:\Program Files\7-Zip` to `PATH` so yazi's archive preview can find
  `7z` (the 7-Zip installer does not add it).
- The profile also points `BAT_CONFIG_PATH`, `EZA_CONFIG_DIR`,
  `RIPGREP_CONFIG_PATH`, `GH_CONFIG_DIR`, `LG_CONFIG_FILE` and
  `YAZI_CONFIG_HOME` at the shared `~/.config` files, appends Git for Windows'
  `usr\bin` to `PATH` and sets `PAGER=less` so bat, delta and `gh` can page,
  exports
  `FZF_DEFAULT_OPTS`, `DO_NOT_TRACK` and `POWERSHELL_TELEMETRY_OPTOUT`, imports
  the vendored Catppuccin module for PSReadLine and `$PSStyle` colors, hooks
  direnv when it is installed, and maps Ctrl+R/Ctrl+T to fzf history/file
  pickers. It forces UTF-8 for redirected output and native-command pipelines so
  PowerShell 5.1 does not write UTF-16 files.
- The profile sets `SHELL` to `pwsh` under PowerShell 7 and to `powershell`
  under Windows PowerShell 5.1, so Zellij panes start in PowerShell instead of
  falling back to `cmd.exe`. The 5.1 shim dot-sources the PS7 profile, and the
  version check keeps each shell pointing at itself.
- PowerShell 7 is the one package winget does not install: its
  `Microsoft.PowerShell` id resolves to the `msixbundle`, whose install
  directory name carries the version, which breaks every cached path on the
  next update. The package script extracts the official win-x64 zip into
  `%ProgramFiles%\PowerShell\7` instead (checksum-verified) and puts it on the
  user `PATH`; `pwsh -File scripts/update-powershell.ps1` from an elevated
  prompt moves an existing install to the latest release. The script itself is
  compatible with Windows PowerShell 5.1 in case chezmoi starts under it.
- The Nerd Font ships as a machine-scope MSI, so install it from an elevated
  window. The managed Windows Terminal and WezTerm configs both select
  `JetBrainsMono Nerd Font`.
- Windows Terminal is the default Windows client and opens PowerShell 7; its
  managed settings live under
  `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState`.
  It copies on select, strips formatting, trims pasted whitespace, keeps the
  default equal-width tabs and uses a 1.5 cell height (manually tuned; WezTerm
  keeps its own 1.1 line height). WezTerm stays installed for WSL-only sessions
  and opens WSL2 directly.
- `run_onchange_after_35-windows-ssh.ps1.tmpl` enables the built-in Windows
  OpenSSH Server on port 22: it installs the `OpenSSH.Server` capability, sets
  the `sshd` service to Automatic and starts it, adds a `Windows SSH (TCP 22)`
  inbound firewall rule for the `Any` profile, and points `DefaultShell` at
  PowerShell 7 (`pwsh.exe`). It needs an elevated shell. WSL2 stays on 2222, so
  both are reachable at the same LAN address.
- `run_onchange_after_40-wsl.ps1.tmpl` sets WSL2 as the default version and
  registers the `Ubuntu` distribution when it is missing. The first
  `wsl --install` that enables the optional Windows features needs an elevated
  shell and sometimes a reboot; the script prints the exact command and exits
  cleanly when it is not elevated. Launch Ubuntu once after it is registered to
  create the Linux user.
- `run_onchange_after_42-docker-desktop.ps1.tmpl` turns on Docker Desktop's
  WSL integration for the `Ubuntu` distribution. The `--quiet` install used by
  winget never does: with no `IntegratedWslDistros` entry in
  `%APPDATA%\Docker\settings-store.json`, Docker Desktop 4.100 leaves the
  distro without `/usr/bin/docker` and `docker` is `command not found` there.
  The script adds `Ubuntu` to that list (the only key needed; Docker Desktop
  keeps its own defaults and writes `EngineTypeWindows` itself), starts Docker
  Desktop and waits for the engine, and only stops Docker Desktop when the list
  actually has to change. Auto-start at login comes from the installer's
  `HKCU\...\Run` entry, not from the `AutoStart` setting. Never install a Linux
  Docker Engine inside WSL2: the distro's `docker` and `docker compose` are the
  ones Docker Desktop injects.
- The managed `~/.wslconfig` keeps `networkingMode=mirrored` and
  `firewall=true`, and allocates most of this 64 GB / 24-thread machine to
  WSL2: `memory=52GB`, `processors=20`, `swap=16GB`, leaving ~12 GB and 4
  threads for Windows desktop apps such as Chrome and WeChat.
  `[experimental]` sets `autoMemoryReclaim=gradual` so freed WSL2 page cache
  returns to Windows. It intentionally sets no VHD limits, and omits DNS
  tunneling and automatic proxy forwarding because the VPN lives on the router,
  not on Windows. The same script creates the Windows Firewall and Hyper-V
  firewall rules for SSH on TCP 2222 and mosh on UDP 60000-61000. Run
  `wsl --shutdown` after the first apply so WSL picks up the new settings;
  create the rules from an elevated shell.
- Run `bootstrap.sh` inside the WSL distro as well; the two sides are
  independent chezmoi installations.

## Emacs and Spacemacs

Emacs is installed on every platform (`emacs` from apt or Homebrew, `GNU.Emacs`
from winget). `run_onchange_after_30-spacemacs.*` clones the Spacemacs
`develop` branch into `~/.emacs.d` on the first apply; an existing checkout is
never switched or overwritten because Spacemacs updates itself (`SPC f e U`).

`dot_spacemacs` is the upstream develop `.spacemacs` template plus the TUNA
ELPA snippet from the develop section of
<https://mirrors.tuna.tsinghua.edu.cn/help/elpa/>. It sets
`configuration-layer-elpa-archives` to the `melpa-cn`, `org-cn` and `gnu-cn`
mirrors, plus `nongnu-cn` because Spacemacs' lock file also uses NonGNU ELPA
and the org layer needs `org-contrib` from it. `org-cn` is kept to match the
published snippet even though TUNA's org mirror currently serves the
orgmode.org website and its `archive-contents` returns 404; the startup warning
is harmless until the mirror is fixed. macOS also installs `gnu-tar`
(Homebrew's `gtar`) because quelpa prefers it over the system BSD tar. The GUI
default font is JetBrainsMono NF at 12 pt medium weight, and
the mode-line theme uses `:separator-scale 1.1` to match the managed WezTerm
profile. The first Emacs start downloads Spacemacs packages through the mirror,
so it needs network access once. Edit the repo copy rather than `~/.spacemacs`;
values Emacs appends at the end of the file are reverted by the next
`chezmoi apply`.

The enabled layers cover editing and navigation (`auto-completion`,
`better-defaults`, `git`, `helm`, `multiple-cursors`, `syntax-checking`,
`treemacs`, `version-control`) and the common languages `python`, `javascript`,
`typescript`, `html` (which also handles CSS/SCSS/Less), `yaml`, `json`, `lua`,
`markdown`, `org`, `shell-scripts`, `toml` and `windows-scripts` (batch files
and PowerShell). The `tern` and `tide` tool layers are enabled because the
`javascript` layer defaults to the tern backend and the `typescript` layer
defaults to tide; without them Emacs reports a missing backend when the first
JavaScript or TypeScript file is opened. `tide` bundles its own `tsserver`, so
it needs no separate npm install, and the `tern` layer stays inert unless the
`tern` binary is on `PATH`. Python is the only language that formats on save:

- `syntax-checking` runs Flycheck, which prefers its built-in `python-ruff`
  checker when `ruff` is on `PATH` (Flycheck 39+).
- The `lua` layer uses the pure-Emacs `lua-mode` backend, and Flycheck's
  built-in `lua` checker syntax-checks with `luac -p`. Lua is installed on
  every platform for that reason (`lua5.4` on apt, `lua` on Homebrew,
  `DEVCOM.Lua` on winget); Ubuntu ships `lua5.4`/`luac5.4`, so the package
  script links them to `lua`/`luac` in `~/.local/bin`.
- The Python layer is configured with `python-formatter 'ruff` and
  `python-format-on-save t`. Spacemacs uses the `ruff-format` package for both
  the on-save hook and `SPC m =` on the current buffer.
- The other languages have no on-save formatter and no formatter wiring in
  `dotspacemacs/user-config`. `prettier`, `shfmt` and `shellcheck` are still
  installed by the package scripts, but only as CLI tools; Spacemacs does not
  call them.
- `dotspacemacs/user-init` adds the Homebrew directories to `exec-path` before
  packages load, so quelpa uses `gtar` instead of macOS' BSD tar; BSD tar adds
  AppleDouble `._*` members that break the `code-review` build.
- `dotspacemacs/user-config` adds `~/.local/bin`, the Homebrew directories on
  macOS and the WinGet/npm directories on Windows to `exec-path`, so GUI Emacs
  finds `ruff` and `opencode`. `dotspacemacs/user-init` adds fnm's default
  Node.js alias there too, before command-line files are visited, so tide's
  bundled `tsserver` can run even when Emacs is opened directly on a .js or
  .ts file.

On Windows the script also sets the user-scope `HOME` variable to
`%USERPROFILE%` when no `HOME` is defined. Emacs otherwise uses
`%APPDATA%\Roaming` as `~`, which would miss `~/.emacs.d` and the managed
dotfiles. The PowerShell profile mirrors that value into the current session;
open a new shell (or sign out) after the first apply so GUI Emacs picks it up.

The GNU Emacs installer does not add its versioned
`C:\Program Files\Emacs\emacs-*\bin` directory to `PATH`. The PowerShell profile
resolves the newest installed version and prepends its `bin` directory, so
terminal sessions get `emacs`, `emacsclient` and `etags` without pinning a
version that breaks on the next Emacs upgrade. The `e` abbreviation opens
`emacs -nw`, matching fish.

## Machine-specific values

The template data lives in `.chezmoi.toml.tmpl`:

```toml
[data]
    name = "..."
    email = "..."
    editor = "nvim"
    installOptionalApps = false
    isWSL = true
    isMacOS = false
    isWindows = false
```

Use them in any template, for example:

```fish
{{ if .isWSL }}set -gx BROWSER wslview{{ end }}
```

For values that must differ per machine, add a `promptStringOnce` entry and use
it in the relevant template. Avoid separate dotfiles when one conditional line
will do.

## Testing changes safely

Render everything into a scratch directory without running scripts or touching
your home directory:

```sh
mkdir -p /tmp/chezmoi-test
chezmoi init --apply=false --promptDefaults \
  --source . \
  --destination /tmp/chezmoi-test/home \
  --config /tmp/chezmoi-test/chezmoi.toml

chezmoi apply --dry-run --verbose \
  --source . \
  --destination /tmp/chezmoi-test/home \
  --config /tmp/chezmoi-test/chezmoi.toml
```

Render one template:

```sh
chezmoi execute-template --source . < dot_config/fish/config.fish.tmpl > /tmp/config.fish
fish -n /tmp/config.fish     # syntax check
```

Windows PowerShell 5.1 does not support `<` redirection, so use
`Get-Content -Raw dot_config/fish/config.fish.tmpl | chezmoi execute-template --source .`.
`sh scripts/check.sh` renders and checks every template in one step.

To render the other operating systems' branches from one machine, override the
template data that the scripts read:

```sh
chezmoi execute-template \
  --override-data '{"chezmoi":{"os":"linux"},"isWSL":true,"isMacOS":false,"isWindows":false}' \
  --source . < run_onchange_before_10-install-packages.sh.tmpl | sh -n
```

Use `"os":"darwin"` with `isMacOS` or `"os":"windows"` with `isWindows` for the
other branches. CI does this by running the checks on all three runners.

Check what chezmoi manages and would change:

```sh
chezmoi status
chezmoi diff
chezmoi managed
chezmoi verify
```

## Troubleshooting

- **`chsh` asks for a password / fails** — rerun `chezmoi apply`. On a minimal
  server, make sure sudo is configured for your user.
- **A winget package in the list fails** — IDs occasionally change. Run
  `winget search <name>`, update the list, and rerun `chezmoi apply`.
- **winget prints `Unrecognized command: '...\winget.exe'` on a fresh
  Windows machine** — a known winget race when commands run back-to-back. The
  scripts retry automatically; if it still fails, run `winget source update`
  and rerun `chezmoi apply`.
- **Optional apps did not install** — check that `installOptionalApps = true`
  is under `[data]` in `~/.config/chezmoi/chezmoi.toml`; the
  `50-optional-apps` scripts render empty and are skipped when it is false.
- **fish is not the default shell after WSL setup** — close the terminal and
  reopen it. WSL reads the login shell from `/etc/passwd`, which `chsh`
  updates.
- **Homebrew is missing on a fresh Mac** — the macOS script installs it
  automatically; you may be prompted to install the Xcode Command Line Tools.
- **`scripts/check.sh` reports CRLF line endings** — the repository is LF-only.
  Commit or stash local edits, then normalize the checkout:
  `git add --renormalize . && git checkout -- .`. `core.autocrlf=true` alone is
  not enough: `.gitattributes` sets `eol=lf` for every text file, which is what
  keeps the POSIX scripts and `.shellcheckrc` working on Windows.
- **`chezmoi` asks whether to overwrite `.gitconfig`** — a package installer
  (typically Git LFS for Windows) edited it after the last apply. The managed
  config already contains the LFS clean/smudge/process filters, so accepting
  chezmoi's version is safe; use `chezmoi apply --force` or answer yes.
- **`direnv` throws on Windows PowerShell 5.1** — the hook requires PowerShell
  7.2+, so the profile only loads it there. If the error persists, the 5.1
  profile is stale; run `chezmoi apply` and open a new PowerShell window.
- **Nothing re-runs after editing a script** — only rendered content changes
  trigger `run_onchange_`. Delete the script's `entryState` key as shown above
  to force a run.
- **Starship reports `Unknown key: jj_bookmark`** — the managed preset requires
  Starship >= 1.27.0. The install script upgrades Ubuntu's packaged 1.22.1 into
  `~/.local/bin`; if the warning persists, check that `command -v starship`
  resolves to `~/.local/bin/starship` and re-run `chezmoi apply`.
- **`node`/`npm` are missing or the wrong version** — Node.js comes from fnm on
  every platform. When the fnm download does not succeed, `chezmoi apply` ends
  with `still missing after this run: node` and the install script is re-run on
  the next apply. fnm already uses the TUNA mirror (`FNM_NODE_DIST_MIRROR`, see
  above); if the mirror is also unreachable, fix the network or run
  `fnm list`, `fnm install --lts` and `fnm default lts-latest` by hand, then
  open a new shell (`fnm env --use-on-cd` is sourced by fish and by the
  PowerShell profile). If a machine previously installed Node.js with apt,
  Homebrew or winget, remove it (`sudo apt-get remove nodejs npm`,
  `brew uninstall node prettier`, or `winget uninstall OpenJS.NodeJS.LTS`) so
  the fnm version wins.
- **`yt-dlp` warns that no JavaScript runtime is available** — the optional
  apps install Deno, and `~/.config/yt-dlp/config` sets `--js-runtimes deno`.
  Check `deno --version`; on Linux the official installer puts it in
  `~/.deno/bin`, which fish adds to `PATH`.
- **Git output is plain or `git diff` errors about `delta`** — the managed
  `core.pager` is `delta || less -FRX`, so a missing delta falls back to less.
  Install it (`sudo apt-get install git-delta`, `brew install git-delta` or
  `winget install dandavison.delta`) and re-run `chezmoi apply`. If delta runs
  but the Catppuccin theme is unknown, upgrade delta; the config still works
  with delta's bundled default theme.
- **LFS repositories check out pointer files** — `git lfs version` must succeed.
  The filters are already in `~/.gitconfig`; do not run `git lfs install`
  (chezmoi would restore the managed file and remove its edits). On Windows the
  installer writes `C:\Program Files\Git LFS`, which is added to the persisted
  `PATH`; open a new shell if `git lfs` is not found there yet.
- **`ssh` complains about a `ControlPath` socket** — stale multiplexing sockets
  are safe to remove: `rm -f ~/.ssh/control-*`. Multiplexing is only enabled on
  Unix; Windows OpenSSH does not support it.
- **tmux over ssh reports `missing or unsuitable terminal: xterm-ghostty`** (and
  Delete or the arrow keys stop working) — the remote lacks Ghostty's terminfo
  entry, which `ssh-terminfo` cannot install without `tic`. Follow the SOP in
  "Remote hosts and `xterm-ghostty` terminfo" above.
- **`bat` warns `Pager 'less' not found, outputting to stdout instead`** —
  Windows ships no `less`, and the Git for Windows installer adds only `Git\cmd`
  to `PATH`. The profile appends Git's `usr\bin` to `PATH` and sets `PAGER=less`;
  re-run `chezmoi apply` and open a new shell, then check `Get-Command less`.
  Use `bat --paging=never` for one-off unpaged output.
- **`bat` says the Catppuccin theme is unknown** — bat 0.26+ bundles it and the
  Homebrew and winget builds are new enough. Ubuntu 26.04 still packages 0.25.0,
  so the theme is managed in `~/.config/bat/themes/` there and compiled by
  `run_onchange_after_55-bat-theme.sh.tmpl`; run `bat cache --build` after
  deleting `~/.cache/bat`. If an even older binary is first on `PATH`, upgrade
  it or remove the `--theme` line from `~/.config/bat/config`.
- **VS Code shows its default theme** — the extension install is best-effort and
  only runs while `code` is available. Open a new shell and run
  `code --install-extension Catppuccin.catppuccin-vsc`; the managed settings
  already select "Catppuccin Mocha".
- **A Catppuccin theme is missing (btop, eza, Neovim, tmux, OpenCode, VS Code
  or yazi)** — run `chezmoi apply`. eza reads `EZA_CONFIG_DIR`, OpenCode reads
  `~/.config/opencode/cli.json` (not `opencode.json`), yazi reads
  `YAZI_CONFIG_HOME` (set by the PowerShell profile) or `~/.config/yazi` on
  Unix, and tmux needs the plugin cloned by
  `run_onchange_after_56-tmux-catppuccin.sh.tmpl` (git plus network). Neovim
  0.12+ installs `catppuccin/nvim` with `vim.pack` on its first start, so it
  also needs git plus network; a failed clone shows a warning and leaves the
  default colors. Neovim 0.11 (Ubuntu 26.04) has no `vim.pack` and keeps the
  default colors by design. btop rewrites `btop.conf` when its settings change,
  so `chezmoi apply` restores the managed theme and defaults.
- **`gh`, `lazygit` or `rg` ignores the managed config** — they read
  `GH_CONFIG_DIR`, `LG_CONFIG_FILE` and `RIPGREP_CONFIG_PATH`, which fish and
  the PowerShell profile export. Start a new shell after applying, and check
  `echo $env:GH_CONFIG_DIR` (PowerShell) or `echo $GH_CONFIG_DIR` (fish).
- **A command resolves to `/mnt/c/...`** — WSL appends the Windows `PATH`, so
  `prettier`, `zellij`, `emacs` and similar tools can fall through to a Windows
  shim when no native binary exists. The install scripts ignore `/mnt` and
  `*.exe` when probing, so re-run `chezmoi apply` to install the native package
  instead of invoking the Windows executable.
- **OpenCode fails with `Managed service port ... already in use` in WSL** —
  mirrored networking reserves a 4096-port block on the Windows host for the
  guest's ephemeral ports, so a fixed port can be unbindable even though
  `netstat`/`ss` show nothing. A fresh install is pinned to 48800 by
  `run_onchange_after_60-opencode-port.sh.tmpl`; if an existing install still
  fails, run `opencode service set port 48800`. If the block ever moves,
  `cat /proc/sys/net/ipv4/ip_local_port_range` shows its current position.
- **apt still downloads from archive.ubuntu.com** — the 05 script only runs on
  Ubuntu. Check `/etc/os-release` (`ID=ubuntu`) and run `chezmoi apply`. The
  original source file is preserved as `*.orig`.
- **WezTerm opens PowerShell or cannot find the WSL distro** — the distro name
  in `dot_config/wezterm/wezterm.lua` must match `wsl --list --quiet`; update
  `distribution` and reload the config.
- **Windows Terminal still shows old settings or duplicate Ubuntu profiles** —
  restart Windows Terminal after `chezmoi apply`. If the distro is not named
  `Ubuntu`, update the `Ubuntu` profile commandline in
  `AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`.
- **WSL/Ubuntu was not installed** — the first `wsl --install` needs an elevated
  PowerShell and possibly a reboot. Run `wsl --install --no-distribution`, reboot
  if asked, then re-run `chezmoi apply` (delete the
  `40-wsl.ps1` `entryState` key to force it).
- **Cannot reach the Windows host over SSH** — the OpenSSH Server capability
  and `sshd` setup need an elevated apply. Check `Get-Service sshd`,
  `Get-WindowsCapability -Online -Name OpenSSH.Server*`, and
  `Get-NetFirewallRule -DisplayName 'Windows SSH (TCP 22)'`. If the service
  failed to start because WSL was holding port 22, run `wsl --shutdown` and
  restart the service. After connecting, `$PSVersionTable.PSVersion` should
  report 7.x; if it reports 5.1, check `Get-ItemProperty HKLM:\SOFTWARE\OpenSSH`
  for the `DefaultShell` value.
- **Cannot reach WSL2 over SSH or mosh from another machine** — check that
  `~/.wslconfig` contains `networkingMode=mirrored`, run `wsl --shutdown`, and
  reopen Ubuntu. Confirm the rules exist (`Get-NetFirewallRule -DisplayName
  'WSL2 *'` and `Get-NetFirewallHyperVRule -Name 'WSL2-*'`). If an earlier
  non-elevated apply skipped them, delete the `40-wsl.ps1` `entryState` key (see
  above) and re-run `chezmoi apply` from an elevated shell. Inside Ubuntu,
  `sudo sshd -T | grep -i '^port'` should report 2222, `sudo ss -lntp | grep
  2222` should show the listener, and `systemctl status ssh.socket` should be
  active. The mosh UDP range 60000-61000 must not be blocked by a network
  firewall between the client and Windows.
- **WSL apt reports a half-configured `openssh-server`** — mirrored networking
  means the Windows OpenSSH server owns port 22, so `openssh-server`'s postinst
  cannot start `ssh.socket` there and leaves dpkg half-configured; every later
  apt transaction then fails. The package script detects this, runs apt with a
  temporary `policy-rc.d` (exit 101) and repairs dpkg with `dpkg --configure -a`
  before installing, so `chezmoi update && chezmoi apply` converges. To repair
  by hand, install the same guard with
  `sudo sh -c 'printf "#!/bin/sh\nexit 101\n" > /usr/sbin/policy-rc.d'` and
  `sudo chmod 755 /usr/sbin/policy-rc.d`, run `sudo dpkg --configure -a`, then
  remove `/usr/sbin/policy-rc.d` and re-apply. The SSH socket takes effect
  after the restart.
- **WSL sshd fails with `Address already in use`** — another WSL distribution,
  a leftover `sshd`, or a manually re-ported Windows sshd already holds port
  2222. Check with `Get-NetTCPConnection -LocalPort 2222 -State Listen` in
  PowerShell, then move the other listener or change the WSL port in
  `run_onchange_after_45-wsl-ssh.sh.tmpl` and the firewall rules.
- **Spacemacs did not clone** — check `chezmoi apply` output. A pre-existing
  `~/.emacs.d` that is not a git checkout is intentionally left alone, and the
  clone needs git plus network access. An existing checkout on another branch
  triggers a warning instead of an automatic switch; run
  `git -C ~/.emacs.d checkout develop` to move it. Delete the script's
  `entryState` key to retry after fixing either.
- **Emacs on Windows ignores `~/.emacs.d`** — Emacs uses `%APPDATA%\Roaming`
  unless `HOME` is set. The Spacemacs script sets user-scope `HOME` when it is
  missing; open a new shell or sign out so GUI Emacs sees it.
