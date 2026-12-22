# AGENTS.md

chezmoi dotfiles for Ubuntu 26.04+/WSL2, macOS and Windows 11 26H2+. Correctness
means templates render, the static checks pass and chezmoi is in sync. `scripts/check.sh`
renders the templates and runs the available linters; `.github/workflows/ci.yml`
runs it on Linux, macOS and Windows. README.md documents the design and per-OS
behavior; README.zh-CN.md is its Chinese translation (keep both in sync and list
it in `.chezmoiignore`); this file only records what agents otherwise get wrong.

## Verify before claiming a change works

- Apply, then check: `chezmoi apply`, `chezmoi status` (must print nothing),
  `chezmoi verify` (exit 0). Editing files in this checkout does not change
  `$HOME` until `chezmoi apply` runs.
- If chezmoi points at the default source (`~/.local/share/chezmoi`) and it is
  missing, pass `--source .`; local-checkout bootstraps pin `sourceDir` to the
  checkout path.
- Render one template: `chezmoi execute-template --source . <file.tmpl>`.
  Windows PowerShell 5.1 does not support `<`; use
  `Get-Content -Raw <file> | chezmoi execute-template`.
- Inspect a rendered target with `chezmoi cat <target>` (e.g.
  `chezmoi cat ~/.gitconfig`).
- Syntax-check rendered output: `sh -n` (POSIX; use Git Bash on Windows),
  `fish -n`, and `[System.Management.Automation.Language.Parser]::ParseFile`
  for `.ps1`.
- `chezmoi init` name/email prompts are a TUI and ignore piped stdin. Use
  `--promptDefaults` for non-interactive runs or they hang.
- Test without touching the real home using the scratch `--source`,
  `--destination` and `--config` commands in README "Testing changes safely".
- Run `sh scripts/check.sh` after editing scripts or templates. It renders every
  template into a temporary tree, then runs `sh -n`, `shellcheck`, `shfmt`,
  `fish -n`, the PowerShell parser, JSON/TOML/YAML/Lua checks, `git config`,
  `ssh -G -F`, Emacs `check-parens` and `actionlint` when those tools are
  installed. It finds `python3` or `python` (ignoring broken Store aliases) and
  falls back to `ConvertFrom-Json` for the Windows JSON check. It also fails
  when the index or working tree contains CRLF (the repository is LF-only).

## chezmoi rules that are easy to get wrong

- `dot_x` maps to `~/.x`, `dot_config/y` to `~/.config/y`, everything else maps
  under `$HOME`; `Documents/...` and `AppData/...` are Windows-only.
- `.tmpl` files are Go templates. `.chezmoiignore` and `run_onchange_*` are also
  templates, and `.chezmoiignore` patterns match **target** paths.
- Every source file is a managed target unless listed in `.chezmoiignore`. New
  root docs must be added there or they get copied into `$HOME` (README.md and
  AGENTS.md are ignored this way). Repo-only tooling (`.gitattributes`,
  `.shellcheckrc`, `.github/**`, `scripts/**`, and the `bootstrap.*.tmpl`
  sources) is ignored for the same reason. The managed `~/.editorconfig` comes
  from `dot_editorconfig.tmpl`, which includes the repo `.editorconfig` so both
  stay in sync. Do **not** add `.editorconfig` to `.chezmoiignore`: patterns
  match target paths, so it would also ignore the managed `~/.editorconfig`.
- Scripts run in lexical order (`10-`, `20-` prefixes); `before_`/`after_` choose
  the apply phase.
- Any rendered byte change in a `run_onchange_` script (even a comment) makes
  chezmoi re-run it on the next apply. Don't edit them casually on a live box.
- A `run_onchange_` script that exits 0 is recorded as done even when a
  download failed, so the package scripts verify the tools they are
  responsible for at the end (Node.js after fnm, prettier, AWS CDK, git-lfs)
  and exit non-zero when one is still missing. chezmoi then reports the failure
  and re-runs the script on the next apply. Individual install failures stay
  warnings so the rest of the list is still attempted; a failed apt batch is
  retried one package at a time and a failed Homebrew batch the same way.
- Adding software means editing the `run_onchange_` install scripts, not
  `bootstrap.*`; bootstrap only installs chezmoi and calls `chezmoi init`.
- `bootstrap.sh` and `bootstrap.ps1` are generated from `bootstrap.*.tmpl` by
  `scripts/render-bootstrap.sh` so they stay standalone while sharing helpers
  from `scripts/lib/`. Edit the templates or libraries, run the renderer, and
  commit both generated files; `scripts/check.sh` fails when they are stale.
  Both accept a repo override and a branch/tag (`--repo`/`--ref`,
  `CHEZMOI_REPO`/`CHEZMOI_REF`, `-Repo`/`-Ref`); an explicit repo wins,
  otherwise a local checkout is used, and `--ref` only applies to cloned
  sources.

## Non-negotiable cross-OS invariants

- Target only Ubuntu 26.04+ and Windows 11 26H2+. Do not add branches or
  caveats for pre-26.04 Ubuntu or older Windows 11 releases; systemd socket
  activation, mirrored WSL networking and the Hyper-V firewall are part of the
  baseline.
- Each `run_onchange_` script is wrapped in `{{ if eq .chezmoi.os "..." }}` and
  must render to whitespace on other OSes; chezmoi skips whitespace-only
  scripts. Existing files use `-}}` trims so they render completely empty.
- The same tool must stay in sync across three lists: apt (linux branch of
  `...install-packages.sh.tmpl`), Homebrew formulas/casks (darwin branch), and
  winget IDs (`...install-packages.ps1.tmpl`). Tools apt may not package need a
  `case` fallback in the linux branch. Docker is the container runtime on all
  three platforms, but not the same package: Ubuntu Server installs Docker
  Engine from apt (`docker.io`, `docker-compose-v2`, `docker-buildx`), while
  Windows and macOS install Docker Desktop (`Docker.DockerDesktop` and the
  `docker-desktop` cask). WSL2 must not install a Linux Docker Engine: it uses
  Docker Desktop's WSL integration, configured by
  `run_onchange_after_42-docker-desktop.ps1.tmpl`, so `docker` and
  `docker compose` inside the distro talk to the Windows engine. Detect WSL via
  `/proc/version` (or `.isWSL`) before adding the Engine packages. The
  integration itself links `/usr/bin/docker` and puts the Linux user in the
  `docker` group, so a shell opened before the integration was enabled needs a
  restart to pick up the group; do not add the group by hand. Do not add
  podman, uidmap or podman-compose back. mosh is the other
  exception: there is no native Windows build or winget package, so the Linux
  branch installs it in both Ubuntu Server and WSL2 Ubuntu. ollama is
  not packaged by apt (only the `python3-ollama` client library), so the Linux
  branch installs it with the upstream `https://ollama.com/install.sh` script.
  It is also not installed natively on Windows: use the WSL2 Ollama.
  `gnu-tar` is the macOS-only exception: quelpa/package-build prefer `gtar`
  over the system BSD tar, which adds AppleDouble `._*` members that break
  Emacs' `package-tar-file-info` when building the code-review package; Linux
  already ships GNU tar and Windows gets it from Git for Windows.
  `bsdextrautils` is the Linux-only exception: it provides `col`, which the
  managed fish `MANPAGER` pipeline uses. macOS ships `col` with the base system
  and fish is not managed on Windows, so it has no Homebrew or winget entry.
  `openssh-server` is the other Linux-only package: it provides the WSL2 sshd,
  which `run_onchange_after_45-wsl-ssh.sh.tmpl` configures on port 2222. The
  script exits on non-WSL kernels, so Ubuntu Server keeps port 22; macOS and
  Windows provide their own SSH servers and need no package entry. Mirrored WSL
  networking shares the Windows host's ports, so port 22 belongs to the Windows
  OpenSSH server and openssh-server's postinst cannot start `ssh.socket` there.
  The package script therefore runs apt with a temporary `/usr/sbin/policy-rc.d`
  that exits 101 (`invoke-rc.d` and `deb-systemd-invoke` both honor it) and
  repairs a half-configured package from an earlier run with
  `dpkg --configure -a`; without that, the failed postinst breaks every later
  apt transaction and the `after_` script never gets to write the 2222 drop-in.
  While WSL has no systemd (the first apply, before `wsl --shutdown`), the
  package script also prepends a temporary no-op `systemctl` to `PATH` (and
  passes it through sudo) while apt runs. Keep both guards; the SSH socket takes
  effect after `wsl --shutdown`.
  `zstd` is Linux-only too: the upstream Ollama installer
  needs it for extraction. `wslu`/`wslview` is not packaged by Ubuntu 26.04; do
  not add it to `PACKAGES`, and keep fish's `BROWSER=wslview` guard for manual
  installs.
  `git-lfs` (`git-lfs` on apt/Homebrew, `GitHub.GitLFS` on winget) and
  `git-delta` (`git-delta` on apt/Homebrew, `dandavison.delta` on winget) are
  mandatory in all three lists. The LFS clean/smudge/process filters live in
  `dot_gitconfig.tmpl`; never run `git lfs install`, because it edits the
  managed `~/.gitconfig` and the next `chezmoi apply` removes the filters.
  `core.pager` is `delta || less -FRX`, so a missing delta still leaves a
  working pager. `direnv` is also in all three lists and is hooked by fish and
  the PowerShell profile. `rclone` is in all three lists as a mandatory
  development tool (`rclone` on apt/Homebrew, `Rclone.Rclone` on winget).
  `ffmpeg` is in all three lists as a mandatory
  development tool (`ffmpeg` on apt/Homebrew, `Gyan.FFmpeg` on winget) and
  provides `ffprobe` on every platform; do not move it back into the optional
  lists. Windows must use the official Gyan.dev builds, not yt-dlp's
  `yt-dlp.FFmpeg` distribution, because both put `ffmpeg.exe`/`ffprobe.exe` on
  `PATH`; the Windows script warns while the old package is still installed.
  `yazi` is in all three lists (`yazi` on Homebrew and winget's `sxyazi.yazi`;
  Ubuntu 26.04 does not package it, so the Linux branch falls back to the
  upstream `yazi-<arch>-unknown-linux-musl.zip` release and installs both `yazi`
  and `ya` into `~/.local/bin`). `sxyazi.yazi` is a zip-based portable package,
  so winget extracts it under `%LOCALAPPDATA%\Microsoft\WinGet\Packages` and
  adds that versioned directory to the user `PATH` instead of creating shims in
  `WinGet\Links`; the Windows script therefore probes the package directory as
  well, see the yazi check in `...install-packages.ps1.tmpl`. Its helpers are
  mandatory too: `file` on apt/Homebrew (Windows uses Git for Windows'
  `file.exe` through `YAZI_FILE_ONE`), `7zip`/`sevenzip`/`7zip.7zip`,
  `poppler-utils`/`poppler`/`oschwartz10612.Poppler`,
  `resvg`/`linebender.resvg` and `imagemagick`/`ImageMagick.ImageMagick`, plus
  the Linux-only `wl-clipboard` and `xclip` (macOS and Windows have native
  clipboard support). ffmpeg, jq, fd, ripgrep, fzf and zoxide are already in the
  lists. Do not drop the helper packages: without them yazi silently degrades
  archive, PDF, SVG, font/HEIC/JPEG XL previews and clipboard integration.
  yazi's archive preview spawns `7zz` or `7z` from `PATH`, and 7-Zip's own
  installer does not add `C:\Program Files\7-Zip` to it, so the PS7 profile adds
  that directory; without it zip/tar previews disappear (a manually installed
  NanaZip used to supply the command).
  Ubuntu names the `fd` and `bat` binaries `fdfind` and `batcat`; the Linux
  package script links them into `~/.local/bin` as `fd` and `bat` for scripts,
  fzf, Emacs and non-fish shells. Keep the fish wrappers as the fallback.
  Blender is a mandatory development tool in all three lists: `blender` on apt,
  `blender` cask on macOS and `BlenderFoundation.Blender` on winget. It belongs
  in the main install script rather than the optional apps stage.
  `lua` is in all three lists because Flycheck's built-in `lua` checker runs
  `luac -p` for the Spacemacs `lua` layer: `lua5.4` on apt, `lua` on Homebrew
  and `DEVCOM.Lua` on winget. Ubuntu's package exposes `lua5.4`/`luac5.4`, so
  the same loop links them as `lua`/`luac`; the Linux and macOS branches verify
  `luac` afterwards.
- Desktop-only extras are intentional: WeChat DevTools and Postman are
  development tools installed on macOS (`postman`, `wechatwebdevtools` casks)
  and Windows (`Postman.Postman`, `Tencent.WeixinDevTools`), not on Linux. The
  opt-in `installOptionalApps` lists in `run_onchange_after_50-optional-apps.*`
  exist on all three platforms and must stay optional and disjoint from the
  mandatory lists: do not move them into the mandatory lists, duplicate them
  across both stages, or add an apt branch to the macOS/Windows scripts. The
  Linux list (`run_onchange_after_50-optional-apps-linux.sh.tmpl`) is CLI-only
  and owns `deno` and `yt-dlp`; it does not need root any more now that ffmpeg
  lives in the mandatory apt list.
  Their templates read the flag with `(get . "installOptionalApps")`, so
  configs created before the key existed still render as disabled.
  Comfy Desktop is a Windows-only development tool (`Comfy.ComfyUI-Desktop` on
  winget), installed unconditionally by the main install script rather than the
  optional apps stage.
- Node.js is the deliberate exception: it is never installed by apt, Homebrew or
  winget's `OpenJS.NodeJS.LTS`. The Linux branch installs fnm with its upstream
  installer (`--skip-shell --install-dir ~/.local/share/fnm`), the macOS branch
  installs the `fnm` formula, and the Windows branch installs `Schniz.fnm` with
  winget; all three then run `fnm install --lts` and
  `fnm default lts-latest`. Do not add `nodejs`/`npm` back to PACKAGES, `node`
  to BREW_PACKAGES, or the `prettier` formula (it depends on Homebrew Node.js).
  fnm downloads from nodejs.org unless `FNM_NODE_DIST_MIRROR` is set, so all
  three install branches plus fish and the PS7 profile point it at the TUNA
  mirror `https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/` (keep the
  trailing slash; fnm appends `index.json` and the version directories).
  fish sources `fnm env --use-on-cd` and the PS7 profile runs
  `fnm env --use-on-cd --shell powershell`. Spacemacs does not use Node.js for
  formatting or linting. Its only Node.js-backed feature is the
  JavaScript/TypeScript `tide` backend, which runs the `tsserver` bundled with
  the `tide` package, so `dotspacemacs/user-init` keeps fnm's default alias on
  `exec-path` (before command-line files are visited); do not grow any other
  `node` dependency.
- PowerShell 7 is the other Windows-only exception and is not in the winget
  list: winget's `Microsoft.PowerShell` id resolves to the `msixbundle`, whose
  install directory name carries the version, so any cached path dies on the
  next update. `run_onchange_before_10-install-packages.ps1.tmpl` extracts the
  official `PowerShell-<version>-win-x64.zip` into
  `%ProgramFiles%\PowerShell\7` through `scripts/lib/powershell.ps1` and puts
  that directory on the user PATH, and `pwsh -File
  scripts/update-powershell.ps1` (elevated) re-extracts the latest release. Do
  not add it back to `$packages`, and do not reinstall the Store app: the
  version-free directory is what sshd and Windows Terminal depend on.
- AWS CLI is in all three package lists (`awscli` on apt/Homebrew,
  `Amazon.AWSCLI` on winget). AWS CDK ships only through npm, so each branch
  installs `aws-cdk` after fnm: `~/.local` on Unix and `%APPDATA%\npm` on
  Windows, the same prefixes as prettier.
- Optional yt-dlp always gets its strongly recommended dependencies. ffmpeg/
  ffprobe are mandatory in all three package lists now, so the optional stage
  only adds yt-dlp-ejs and Deno: Linux installs Deno with the upstream
  installer into `~/.deno/bin` (`-y --no-modify-path`, added by fish and the
  profile; without `-y` the bundled shell setup still prompts and defaults to
  editing `~/.bashrc` and `~/.profile`) and `yt-dlp[default]` with uv; macOS
  uses the `deno` and `yt-dlp` formulae; Windows uses `DenoLand.Deno` and
  `yt-dlp.yt-dlp`. `dot_config/yt-dlp/config` selects `--js-runtimes deno`,
  allows `--remote-components ejs:npm` and sets
  `--download-archive ./archive.txt` (relative to the current directory).
- OpenCode is not packaged by apt: Linux uses its upstream installer into
  `~/.opencode/bin` (already on the script's and fish's `PATH`), macOS uses the
  `anomalyco/tap/opencode-v2` Homebrew tap outside `BREW_PACKAGES`, and Windows
  uses `Anomaly.OpenCode`. Ruff is in all three lists (apt falls back to
  `uv tool install ruff`).
- VS Code is a desktop client, not a Linux package: macOS installs the
  `visual-studio-code` cask and Windows installs `Microsoft.VisualStudioCode`
  with winget. Do not add a GUI package to the apt list; WSL uses the Windows
  build over Remote-WSL and the `code` command comes from the Windows `PATH`.
  The settings live once in `dot_config/vscode/settings.json`, which is
  repo-only (ignored in `.chezmoiignore`) and included by the macOS
  (`Library/Application Support/Code/User/settings.json.tmpl`) and Windows
  (`AppData/Roaming/Code/User/settings.json.tmpl`) user settings targets.
  `run_onchange_after_57-vscode-catppuccin.sh.tmpl` and `.ps1.tmpl` install the
  `Catppuccin.catppuccin-vsc` extension, which supplies the managed
  "Catppuccin Mocha" theme; keybindings stay unmanaged so personal bindings
  survive `chezmoi apply`.
- Prettier is installed through npm on Linux, macOS and Windows (on Unix it
  runs after fnm has put Node.js on `PATH`, into `~/.local`). shfmt and
  shellcheck are in all three lists. Spacemacs uses none of them: only the
  python layer formats on save
  (`python-formatter 'ruff`, `python-format-on-save t`). Do not re-add a
  prettier-js hook, the web/config `*-fmt-on-save` variables or
  `shell-scripts-format-on-save`; the other language layers are editing,
  completion and Flycheck only. `diffutils` stays in the Homebrew list for
  `gdiff`, but prettier-js no longer configures `prettier-js-diff-command`.
- Shell abbreviations are defined twice: fish in
  `dot_config/fish/config.fish.tmpl` and PowerShell in the PS7 profile. Keep
  the two lists in sync; use functions in PowerShell where the alias needs
  arguments (`ll`, `za`, `e`, …). Both shells define `e` → `emacs -nw`, the
  same `gco`/`gsw`/`grb`/`gaa`/`gpush`/`gpull` Git helpers, `mkcd` and
  `reload`; the profile only adds `e` when `emacs` is on `PATH`.
- Shared tool configs use one environment variable per tool so the same file
  works on all three platforms: `BAT_CONFIG_PATH`, `EZA_CONFIG_DIR`,
  `RIPGREP_CONFIG_PATH`, `GH_CONFIG_DIR` and `LG_CONFIG_FILE`. fish and the PS7
  profile must export all five; `dot_config/bat/config`,
  `dot_config/eza/theme.yml`, `dot_config/ripgrep/config`,
  `dot_config/gh/config.yml` and `dot_config/lazygit/config.yml` are the
  managed files. `EZA_CONFIG_DIR` is what makes the eza theme work on Windows.
  `GH_CONFIG_DIR` also keeps `gh auth login` data out of `%APPDATA%`;
  `hosts.yml` stays unmanaged. Yazi uses `YAZI_CONFIG_HOME` because it reads
  `%APPDATA%\yazi\config` on Windows; the PS7 profile points it at
  `~/.config/yazi` so `dot_config/yazi/theme.toml` is shared. Windows also sets
  `YAZI_FILE_ONE` to Git for Windows' `usr\bin\file.exe`, the only supported
  `file(1)` provider there. fish does not need either variable.
- Catppuccin Mocha is the only theme. Every installed CLI/TUI tool with an
  official Catppuccin port uses the Mocha flavor and the mauve accent: bat,
  btop, delta, eza, fish, fzf, lazygit, Neovim, OpenCode, PowerShell, Spacemacs,
  Starship, tmux, VS Code, yazi and Zellij (the terminals already use it).
  Do not add another flavor or a different theme; `htop` has no Catppuccin port
  and keeps its colors. `FZF_DEFAULT_OPTS` must stay identical in fish and the
  PS7 profile.
  Neovim uses the official `catppuccin/nvim` plugin through `vim.pack`; see
  "Generated content" for the version constraints and fallback rules.
  Spacemacs uses the official MELPA `catppuccin-theme` package from
  `dotspacemacs-additional-packages`,
  selects it in `dotspacemacs-themes` and pins `catppuccin-flavor` to `mocha` in
  `dotspacemacs/user-init` (the variable must be set before the theme loads).
  Do not vendor an Emacs theme or switch Spacemacs back to
  `spacemacs-dark`/`spacemacs-light`.
- `dot_ssh/config.tmpl` manages `~/.ssh/config`: `Include ~/.ssh/config.d/*.conf`
  first, keepalives, `AddKeysToAgent`, and ControlMaster/ControlPath/
  ControlPersist on Unix only (Windows OpenSSH does not multiplex). Put
  machine-specific hosts in `~/.ssh/config.d`, never in the managed file. Never
  commit real addresses, host aliases or user accounts either: README and
  AGENTS.md use the `<remote-host>`, `<remote-ip>` and `<remote-user>`
  placeholders for remote hosts, with the Synology NAS as the example.
- `dot_gitconfig.tmpl` owns `core.pager`, `interactive.diffFilter`, the LFS
  filters, `core.autocrlf` (false on Unix, input on Windows), `longpaths` on
  Windows, and the global aliases. `dot_config/git/attributes` is the
  `core.attributesFile`; `dot_gitignore_global` is `core.excludesFile`.
  `empty_dot_hushlogin` is an empty managed target that suppresses the login
  banner; the `empty_` prefix is required because chezmoi treats an empty
  source file as a no-op.
- `.chezmoi.kernel` is empty on Windows, so `.chezmoi.kernel.osrelease` must
  stay behind `eq .chezmoi.os "linux"` (this previously crashed `chezmoi init`
  on Windows).
- Unix scripts are POSIX `sh` with `set -eu`; no bashisms.
- Terminals are client-side and OS-specific. `dot_config/wezterm/wezterm.lua`
  is Windows-only and WSL-only (no PowerShell/cmd launch menu);
  `dot_config/ghostty/config.ghostty` is macOS-only. Both are gated in
  `.chezmoiignore`. Do not add a legacy `config` target: Ghostty loads it after
  `config.ghostty` and it would override the managed file. Ghostty's
  `shell-integration-features` must keep `ssh-terminfo` and `ssh-env`, which are
  off by default: they install the `xterm-ghostty` terminfo entry into the
  remote's `~/.terminfo` (and fall back to `xterm-256color`), without which tmux
  and ncurses on a remote host report
  `missing or unsuitable terminal: xterm-ghostty`. A host without a usable
  `tic`, or one that sets `TERMINFO` (the Synology DSM NAS), needs that entry
  installed by hand where `TERMINFO` points (`/usr/share/terminfo` on DSM),
  because `TERMINFO` overrides `~/.terminfo` and `TERMINFO_DIRS`; `README.md`
  ("Remote hosts and `xterm-ghostty` terminfo") has the SOP, the upload,
  `sudo install`, verification and `ghostty +ssh-cache --add` commands. Do not
  add a per-user fallback instead: a host that sets `TERMINFO` makes it a
  no-op.
- Keep `emacs` in the apt and Homebrew lists and `GNU.Emacs` in the winget
  list. `run_onchange_after_30-spacemacs.*` clones the Spacemacs `develop`
  branch only when `~/.emacs.d` is absent; never switch or overwrite an
  existing checkout.
- `dot_spacemacs` is the upstream develop template plus the TUNA ELPA snippet
  from the develop section of the TUNA ELPA help page in
  `dotspacemacs/user-init()`. On develop the override variable is
  `configuration-layer-elpa-archives` (single dash), not the master-only
  double-dash name. Keep the published snippet format, but it omits NonGNU
  ELPA, which Spacemacs' lock file uses for `org-contrib`, so `nongnu-cn` is
  added; removing it brings back "Package org-contrib is not available".
  `org-cn` stays in the list to match the published snippet, even though
  TUNA's `elpa/org/` currently serves the orgmode.org website and its
  `archive-contents` returns 404; the resulting startup warning is expected
  until TUNA fixes the mirror. On macOS `user-init()` puts Homebrew's bin
  directory on `exec-path` before packages load, so quelpa finds `gtar`
  (installed from the Homebrew list) instead of the system BSD tar. BSD tar
  adds AppleDouble `._*` members that Emacs 31's `tar-mode` exposes, breaking
  quelpa's `code-review` build with "wrong-type-argument arrayp nil". The
  default GUI font
  is JetBrainsMono NF 12 pt medium; the mode-line height uses
  `:separator-scale 1.1`. The theme is the official MELPA `catppuccin-theme`
  (added to `dotspacemacs-additional-packages`; Spacemacs also derives that
  package name from `dotspacemacs-themes '(catppuccin)`), and
  `catppuccin-flavor` is set to `mocha` at the end of `user-init()` because the
  theme reads it when it loads. `SPC T n` still cycles `dotspacemacs-themes`.
  `user-init()` also marks integer-valued variables produced by EditorConfig's
  directory-local integration as safe when they have no safety predicate of
  their own and are not marked risky. The managed
  `~/.editorconfig` is `root = true` with a `[*]` section, so Emacs otherwise
  prompts "The local variables list in <home> or .dir-locals.el contains
  values that may not be safe" for js2-mode's `js2-basic-offset` alias and for
  `powershell-indent-level`. Keep it in `user-init`, not `user-config`:
  Spacemacs runs `user-config` from `emacs-startup-hook`, after command-line
  files (`emacs foo.js`) are already visited, so the prompt would still appear
  there. Never remove this: answering `!` saves `safe-local-variable-values` to
  the custom file, Spacemacs copies them into the managed `~/.spacemacs`, and
  the next `chezmoi apply` drops them.
- `run_onchange_after_20-macos-defaults.sh.tmpl` is macOS-only and renders
  empty elsewhere. It sets `DSDontWriteNetworkStores` and
  `DSDontWriteUSBStores` in `com.apple.desktopservices` so Finder stops
  writing `.DS_Store` on NAS shares and USB/removable media, and restarts
  Finder only when a value changes. The keys are preventive: existing files
  stay, and command-line copies can still create AppleDouble `._*` files.
- The deb822 TUNA apt-mirror logic lives in `scripts/lib/ubuntu-mirror.sh`. The
  `05-ubuntu-mirror` script includes it, and the generated `bootstrap.sh`
  inlines it so prerequisites are fast before chezmoi exists. Only
  `/etc/apt/sources.list.d/ubuntu.sources` is written; the repo targets the
  current Ubuntu LTS, so there is no legacy `sources.list` branch.
- PyPI and Homebrew use TUNA as well. `dot_config/uv/uv.toml` (Unix) and
  `AppData/Roaming/uv/uv.toml` (Windows; uv reads `%APPDATA%` and ignores
  XDG, so `.config/uv/**` is ignored on Windows) are deliberately different.
  The Unix file declares the canonical `pypi` index plus a TUNA
  `[[proxy-index]]`, enabled with `preview-features = ["proxy-index"]`, so local
  uv resolves and downloads through TUNA while `uv.lock` records
  `pypi.org`/`files.pythonhosted.org`; CI and machines without the user-level
  file use PyPI directly. Drop the preview key once the feature stabilizes. The
  Windows file must use a plain TUNA `[[index]]` with no `preview-features` or
  `[[proxy-index]]`: ComfyUI's installer cannot parse those fields and fails.
  Do not add them back to the Windows copy. The
  Linux `ruff` fallback exports `UV_DEFAULT_INDEX` because `before_` scripts run
  before those targets are applied, but skips the mirror when `CI` is set. The
  macOS install branch exports `HOMEBREW_API_DOMAIN` and
  `HOMEBREW_BOTTLE_DOMAIN` from `homebrew-bottles`, and the macOS fish block
  sets both for interactive shells. Do not add
  `HOMEBREW_BREW_GIT_REMOTE`/`HOMEBREW_CORE_GIT_REMOTE`: brew 4+ installs from
  the API, so the two variables above are enough. TUNA no longer mirrors npm, so
  npm packages go through npmmirror via `npm_config_registry` (fish, the PS7
  profile and both install scripts) only outside CI; a CI shell keeps
  `registry.npmjs.org`. Both profiles also export
  `npm_config_omit_lockfile_registry_resolved=true`, so a locally written
  `package-lock.json` omits mirror URLs and CI can install it from the canonical
  registry. Keep the registry an environment variable rather than a managed
  `~/.npmrc`: managing that file would drop npm's `allow-scripts` allowlist,
  which `@opencode/cli` needs.
- Prefer template data (`.name`, `.email`, `.editor`, `.isWSL`, `.isMacOS`,
  `.isWindows`) over per-OS duplicate files.

## Windows specifics

- Profiles: `Documents/PowerShell/Microsoft.PowerShell_profile.ps1.tmpl` (PS7)
  plus the 7-line `Documents/WindowsPowerShell/...` shim for 5.1. The template
  includes `scripts/lib/path.ps1`; add logic only to the PS7 template.
- The profile sets `XDG_*` and `ZELLIJ_CONFIG_DIR` so Neovim, Starship, Zellij
  and WezTerm read `~/.config`. Removing them silently breaks all four. It also
  sets `YAZI_CONFIG_HOME` (yazi reads `%APPDATA%\yazi\config` on Windows) and
  `YAZI_FILE_ONE` (Git for Windows' `file.exe`, yazi's mandatory `file(1)`), and
  exports `BAT_CONFIG_PATH`, `EZA_CONFIG_DIR`, `RIPGREP_CONFIG_PATH`,
  `GH_CONFIG_DIR`, `LG_CONFIG_FILE`, `FZF_DEFAULT_OPTS`, `DO_NOT_TRACK`, and
  `POWERSHELL_TELEMETRY_OPTOUT`, imports the vendored Catppuccin module for the
  PSReadLine and `$PSStyle` colors, hooks
  direnv only on PowerShell 7.2+ (the 5.1 shim loads this file too), maps
  Ctrl+R/Ctrl+T to fzf when available, and forces UTF-8 output.
  It appends Git for Windows' `usr\bin` to `PATH` (never prepends it, so earlier
  entries keep winning) and sets `PAGER=less` when `less` resolves, so bat,
  delta and `gh` page instead of silently printing to stdout: Windows ships no
  `less`, and the Git installer adds only `Git\cmd` to `PATH`.
  It sets `SHELL` (`pwsh` on 7, `powershell` on 5.1) so Zellij panes do not
  fall back to `cmd.exe`; keep the version check because 5.1 dot-sources this
  file. It also adds `%APPDATA%\npm` to `PATH` (npm global installs of prettier
  and aws-cdk), `%ProgramFiles%\Git LFS` when present, and runs
  `fnm env --use-on-cd --shell powershell`; the Node.js MSI used to provide the
  npm paths, so removing them breaks `node`, `cdk` and `prettier`.
- `ssh-copy-id` is an OpenSSH contrib script that ships on Linux but not with
  the Windows OpenSSH client, so the PS7 profile defines a function with the
  same flags (`-i`, `-p`, `-o`, `-f`, `-n`, `-h`). It pipes one public key into
  a single `ssh` session (`exec sh -c '…'`) that creates `~/.ssh` and
  `authorized_keys` with 700/600 and skips a key the remote already has unless
  `-f` is given. Do not add a package for it. PowerShell parameter names are
  case-insensitive, so Linux's `-F` (alternative `ssh_config`) is spelled
  `-SshConfig`; `-i` takes a value and defaults to the newest
  `~/.ssh/id*.pub` without `-cert.pub`.
- Windows Terminal is the default Windows client. Its settings are the managed
  target `AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`,
  which must stay in `.chezmoiignore` on non-Windows. PowerShell 7 is
  `defaultProfile` (GUID `{574e775e-4f2a-5b96-ac1e-a2962a402336}`); the Ubuntu
  profile runs `wsl.exe -d Ubuntu --cd ~`. Keep the font at
  `cellHeight: "1.5"`; it is intentionally taller than WezTerm's 1.1 and was
  manually tuned. Keep `useAcrylic: false` and `opacity: 100`: the blurred
  background looked bad, and WezTerm and the other terminals stay opaque for
  the same reason. Copy-on-select, no copy formatting and trimmed paste are also
  intentional. Do not set `tabWidthMode`: the default equal-width tabs keep the
  close button in a predictable place, which is why compact tabs were removed.
  Windows Terminal renders 24-bit SGR but does not export `COLORTERM`, so TUI
  apps inside WSL fall back to the 256-colour palette: Emacs then approximates
  Catppuccin's `#1e1e2e` background as xterm colour 17 (`#00005f`), which turns
  the whole frame dark blue. fish therefore sets `COLORTERM=truecolor` itself
  when `WT_SESSION` is set and `COLORTERM` is unset. WezTerm and Ghostty export
  it themselves; never overwrite a value the terminal already set, and do not
  drop the guard (it keeps the Linux console and older terminals untouched).
- WezTerm remains installed as the WSL-only alternative and defaults to the
  `WSL:Ubuntu` domain. There is no PowerShell/cmd launch entry; do not add one
  back.
- `Microsoft.WindowsTerminal` and `Microsoft.WSL` belong in the winget list.
  Ubuntu is provisioned by `run_onchange_after_40-wsl.ps1.tmpl` with
  `wsl --install --distribution Ubuntu --no-launch`, not by a winget distro
  package, so it always tracks the current LTS. The first enablement needs an
  elevated shell; the script warns instead of failing when it is not elevated.
- Docker Desktop is the Windows container engine and belongs in the winget list
  as `Docker.DockerDesktop`. `run_onchange_after_42-docker-desktop.ps1.tmpl`
  enables its WSL integration for the `Ubuntu` distribution: Docker Desktop
  4.100 writes no `IntegratedWslDistros` entry on a `--quiet` install, and
  without it the distro gets no `/usr/bin/docker`, so the script adds `Ubuntu`
  to `%APPDATA%\Docker\settings-store.json` and starts Docker Desktop. That
  list is the only key required — do not reintroduce
  `EnableIntegrationWithDefaultWslDistro`, `WslEngineEnabled` or the older
  `settings.json` spelling `wslEngineEnabled`; Docker Desktop merges its own
  defaults and writes `EngineTypeWindows: "wsl2"` by itself. The script stops
  Docker Desktop only when the key is missing, so later applies never restart
  a running engine. Login auto-start is the installer's `HKCU\...\Run` entry,
  not the `AutoStart` setting (Docker Desktop keeps `AutoStart: false` there
  while still starting at login). The first GUI launch may still ask for the
  license.
- Windows SSH is enabled by `run_onchange_after_35-windows-ssh.ps1.tmpl` from
  the built-in `OpenSSH.Server~~~~0.0.1.0` capability, not winget: it sets the
  `sshd` service to Automatic, starts it, and adds a `Windows SSH (TCP 22)`
  inbound firewall rule on the `Any` profile. It also sets the
  `ssh-agent` service (OpenSSH Authentication Agent) to Automatic and starts
  it, because `dot_ssh/config.tmpl` sets `AddKeysToAgent yes`. It sets
  `HKLM:\SOFTWARE\OpenSSH\DefaultShell` to PowerShell 7 (`pwsh.exe`) and
  `DefaultShellCommandOption` to `-c`, preferring
  `%ProgramFiles%\PowerShell\7\pwsh.exe` and then a discovered non-alias
  `pwsh.exe`. sshd resolves that path on every connection and rejects the whole
  account when it is missing (`User ... not allowed because shell ... does not
  exist`), which the client reports as a wrong password. The lookup happens per
  connection, so changing the value needs no `sshd` restart, and because of that
  the value must survive upgrades: never point it at the Store/MSIX directory
  under `WindowsApps` (the version is part of the folder name and disappears on
  every PowerShell update) and never at the execution alias under
  `%LOCALAPPDATA%\Microsoft\WindowsApps` (sshd cannot launch it, and an elevated
  process cannot launch it either). winget's `Microsoft.PowerShell` ships the
  `msixbundle`, not an MSI, so the stable path comes from extracting the
  official `PowerShell-<version>-win-x64.zip` into
  `%ProgramFiles%\PowerShell\7`; `scripts/lib/powershell.ps1` does that for
  `run_onchange_before_10-install-packages.ps1.tmpl`, and
  `pwsh -File scripts/update-powershell.ps1` (elevated) moves an existing install
  to the latest release, which is the only way to update it because winget no
  longer owns it. The old copy keeps working meanwhile, which is the point.
  When no such path exists the script warns and
  removes a stale `DefaultShell` instead of writing an MSIX path, so logins fall
  back to cmd.exe rather than locking the account out. Do not point this at
  `powershell.exe` (5.1). Do not
  add `Microsoft.OpenSSH.Beta` to the winget list. Windows keeps port 22 and
  WSL2 keeps 2222, so both are reachable at the same LAN address. The capability
  and service setup need elevation; keep the warning when chezmoi is not
  elevated.
- `dot_wslconfig` is the Windows-only target `~/.wslconfig` and must stay under
  the non-Windows branch of `.chezmoiignore`. Under `[wsl2]` it sets
  `networkingMode=mirrored`, `firewall=true`, `memory=52GB`, `processors=20`
  and `swap=16GB`; on this 64 GB / 24-thread machine that leaves ~12 GB and 4
  threads for Windows desktop apps (Chrome, WeChat) while giving WSL2 most of
  the resources. `[experimental]` enables `autoMemoryReclaim=gradual` so freed
  WSL2 page cache returns to Windows. Do not add VHD limits, `dnsTunneling` or
  `autoProxy`: the VPN runs on the router, so WSL should use the host's normal
  DNS and proxy behavior. WSL reads the file only when a distribution starts,
  so `wsl --shutdown` is required after it changes. The same 40 script creates
  inbound Windows Firewall **and** Hyper-V firewall rules for TCP 2222 (SSH)
  and UDP 60000-61000 (mosh), because
  mirrored mode is filtered by both. The rules use the `Any` profile; do not
  remove the elevated-shell warning, and keep the
  `{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}` WSL VMCreatorId.
- `run_onchange_after_45-wsl-ssh.sh.tmpl` installs the WSL2 port 2222
  configuration: `/etc/ssh/sshd_config.d/00-chezmoi-wsl.conf` and
  `/etc/systemd/system/ssh.socket.d/zz-chezmoi-port.conf`. It also ensures
  `sockets.target.wants/ssh.socket` exists when the package was configured
  without a live systemd. The repo targets Ubuntu 26.04+, which starts SSH from
  `ssh.socket`; do not add an `ssh.service` or init-script fallback. Changing
  only `sshd_config` leaves the listener on 22, so the `zz-` drop-in must sort
  after the generator's `addresses.conf`, reset `ListenStream=` and set both
  `0.0.0.0:2222` and `[::]:2222`. The script enables and restarts `ssh.socket`
  when systemd is running. OpenSSH `Port` options are cumulative, not
  first-wins, so the script warns when `sshd -T` reports any port other than
  2222. Keep the runtime `/proc/version` check so Ubuntu Server is untouched,
  and keep the firewall port in sync with these drop-ins. Mosh reuses the SSH
  connection and then uses UDP 60000-61000.
- OpenCode's managed service port is pinned to 48800 on WSL2 by
  `run_onchange_after_60-opencode-port.sh.tmpl`. Mirrored networking reserves a
  4096-port block on the Windows host for the guest's ephemeral ports
  (`HcnReserveGuestNetworkServicePortRange(4095)`): it starts at 44620 and steps
  down by 1365 when the window holds an in-use port (44620 -> 43255 -> 41890 ->
  40525 ...), so anything in 40525-48715 can be swallowed on some boots, and the
  derived default (49374 here) sat inside a Hyper-V exclusion. 48800 is above
  every window (the first one ends at 48715) and below the Windows dynamic range
  (49152), so it is neither reserved nor handed out. The port lives in the
  unmanaged `~/.config/opencode/service.json`, which carries the service
  password: change it only with `opencode service set port`, never by editing
  the file. If it breaks, `cat /proc/sys/net/ipv4/ip_local_port_range` shows the
  live window; move the constant outside it and update the script and README.
- On WSL, `bootstrap.sh` idempotently merges `systemd=true` into a `[boot]`
  section of `/etc/wsl.conf` (detected via `/proc/version`) and never overwrites
  the rest of the file. WSL only reads it at distro start, so the restart with
  `wsl --shutdown` is required; the bootstrap itself still runs without systemd.
  Ollama's installer writes the unit but cannot enable it until that restart.
- WSL exposes `nvidia-smi` in `/usr/lib/wsl/lib` but only adds that directory
  to ld.so, not to `PATH`; fish adds it on WSL when the binary exists.
- WSL appends the Windows `PATH`, which includes `/mnt/c/...`. Never use a bare
  `command -v` to decide whether a Linux tool is installed: when the native
  binary is missing, the probe falls through to a Windows shim (the Windows npm
  `prettier` used to suppress the native install). Those shims are slow from
  Linux and mishandle Linux paths, and passing a `/mnt` `fish.exe` to `chsh` or
  `gsudo.exe` to `sudo` is wrong. The Unix scripts use a native-only
  `has`/`native_cmd` helper that rejects `/mnt/*` and `*.exe`; apply the same
  guard to any new install or privilege probe.
- The Nerd Font winget package is a machine-scope MSI and needs elevation;
  winget CLI shims live in `%LOCALAPPDATA%\Microsoft\WinGet\Links`.
- The GNU Emacs installer does not add its versioned
  `%ProgramFiles%\Emacs\emacs-*\bin` directory to `PATH`, so the PS7 profile
  resolves the newest install and prepends it. Keep the version discovery;
  do not pin a version that breaks on the next Emacs upgrade.
- Windows winget calls in `bootstrap.ps1` and the install scripts go through the
  shared `scripts/lib/winget.ps1` retry helpers. Fresh Windows can intermittently
  return `Unrecognized command: '...\winget.exe'` when winget commands run
  back-to-back (winget-cli#5376); keep the retry instead of calling winget
  directly.
- If `Documents` is redirected to OneDrive, chezmoi's `Documents/...` targets
  miss. The 5.1 shim checks both the shell folder and `$HOME\Documents`, but
  check `[Environment]::GetFolderPath('MyDocuments')` before assuming the apply
  path is correct.

## Generated content

- `.editorconfig` is repo-only and the source for `dot_editorconfig.tmpl`,
  which manages `~/.editorconfig` with `include`. Do not duplicate the rules in
  both files.
- `dot_config/zellij/config.kdl.tmpl` is a template so it can set
  `default_shell "pwsh"` on Windows and `"fish"` on Unix; the Windows profile
  points `ZELLIJ_CONFIG_DIR` at it. Keep `theme "catppuccin-mocha"`, which is a
  built-in zellij theme.
- `dot_config/bat/themes/Catppuccin Mocha.tmTheme` is copied verbatim from
  catppuccin/bat (the exact file bat 0.26.1 vendors) and is Linux-only: Ubuntu
  26.04 packages bat 0.25.0, which predates the bundled Catppuccin themes.
  `run_onchange_after_55-bat-theme.sh.tmpl` compiles it into bat's cache, and
  `.chezmoiignore` drops it on macOS and Windows, where the bat builds already
  include the theme. Do not replace the managed theme with a distro fallback
  theme or remove `--theme` from `dot_config/bat/config`.
- `dot_config/btop/btop.conf` is generated by `btop --default-config` with
  `color_theme` switched to `catppuccin_mocha`; btop rewrites the whole file on
  exit, so regenerate it instead of hand-editing. The theme itself is
  `dot_config/btop/themes/catppuccin_mocha.theme`, copied verbatim from
  catppuccin/btop. Both files are Unix-only (btop is not installed on Windows).
- `dot_config/eza/theme.yml` (mocha with the mauve accent),
  `dot_config/delta/themes/catppuccin.gitconfig` and
  `dot_config/fish/themes/catppuccin-mocha.theme` are copied verbatim from the
  corresponding Catppuccin ports. The fish file is the `themes/static` variant
  because Ubuntu 26.04 ships fish 4.2 (4.4+ bundles the theme). The delta file
  is included from `dot_gitconfig.tmpl` and selected with
  `features = catppuccin-mocha`, which also sets the syntax theme.
- `Documents/PowerShell/Modules/Catppuccin/` is the vendored
  catppuccin/powershell module; the PS7 profile imports it by full path so the
  5.1 shim finds it too. It only supplies the palette and the PSReadLine and
  `$PSStyle` colors; do not install it from the gallery or add a second copy
  under `Documents\WindowsPowerShell\Modules`.
- `dot_config/tmux/tmux.conf` sources the `catppuccin/tmux` plugin, cloned at
  tag v2.3.2 by `run_onchange_after_56-tmux-catppuccin.sh.tmpl` (tmux 3.2+
  reads `~/.config/tmux/tmux.conf`). Keep the tag and the config in sync.
- `dot_config/yazi/theme.toml` is `themes/mocha/catppuccin-mocha-mauve.toml`
  copied verbatim from catppuccin/yazi (Mocha with the mauve accent; the file
  includes the icon rules and the mode/status colors). It sets
  `syntect_theme = "~/.config/yazi/Catppuccin-mocha.tmTheme"`, so
  `dot_config/yazi/Catppuccin-mocha.tmTheme` is the same catppuccin/bat theme
  used by `dot_config/bat/themes/Catppuccin Mocha.tmTheme`, copied for yazi on
  all three platforms. Yazi expands the `~` in that path; the Windows profile's
  `YAZI_CONFIG_HOME` makes it resolve to `~/.config/yazi` there too. Do not
  switch to the distro theme or drop the `.tmTheme` file: previews fall back to
  the default syntax colors without it.
- `dot_config/nvim/init.lua` is core Neovim plus one plugin: the official
  `catppuccin/nvim`, installed by Neovim 0.12's built-in `vim.pack`
  (`vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } }, { confirm = false })`)
  and selected with `flavour = "mocha"`. The clone lands in
  `stdpath("data")/site/pack/core/opt/catppuccin`, and `vim.pack` writes
  `~/.config/nvim/nvim-pack-lock.json`; both are machine state and stay
  unmanaged. Keep the `pcall`/`vim.notify` fallback so a missing git or network
  leaves the default colors instead of failing startup, and keep
  `confirm = false` so the first start does not block on `vim.fn.confirm`. Do
  not add a third-party plugin manager, and do not vendor `catppuccin/nvim`
  into the source tree. The whole block sits behind `if vim.pack and
  vim.pack.add`: Neovim 0.11 (Ubuntu 26.04) has no `vim.pack` and keeps the
  default colors by design, so do not add a fallback colorscheme for it.
  `termguicolors` is enabled inside that block (the theme needs true color), so
  a 0.11 editor keeps Neovim's stock colors instead of a true-color default
  scheme; do not move it back to the top-level options.
- OpenCode's theme lives in `dot_config/opencode/cli.json`, not
  `opencode.json`; the built-in `catppuccin` theme is Mocha. `FZF_DEFAULT_OPTS`
  in fish and the PS7 profile must use the same catppuccin/fzf color string.
- `dot_config/starship.toml` is the `catppuccin-powerline` preset plus one
  local override: `[python] python_binary` tries
  `uv run --no-python-downloads --no-project python` and then falls back to
  `python3`/`python`. Regenerate with
  `starship preset catppuccin-powerline -o dot_config/starship.toml` instead of
  hand-editing, then re-add that override; the prompt requires the JetBrainsMono
  NF font.
- The `Catppuccin Mocha` scheme and theme in the Windows Terminal settings are
  copied verbatim from <https://github.com/catppuccin/windows-terminal>
  (`mocha.json` and `mochaTheme.json`). Do not retype or reorder those colors;
  copy the upstream files again when they change.
