# dotfiles

[English](README.md) | [简体中文](README.zh-CN.md)

面向 **Ubuntu 26.04+**（含 WSL2）、**macOS** 和 **Windows 11 26H2+** 的
chezmoi 托管 dotfiles。

设计原则：

- **开发者体验优先** —— shell、提示符、编辑器、终端以及 Git/SSH 工具一起配置，
  新机器上手即用：`fd`/`bat` 使用上游名称、全链路 Catppuccin 主题、`fzf`
  历史搜索、SSH 连接复用、Git LFS 与 delta，一条 `chezmoi apply` 修复整套环境。
- **处处 Catppuccin Mocha** —— 所有提供官方 Catppuccin 移植的 CLI/TUI 工具
  都使用 Mocha 配色和 mauve 强调色：bat、btop、delta、eza、fish、fzf、
  lazygit、Neovim、OpenCode、PowerShell、Spacemacs、Starship、tmux、
  VS Code、yazi 和 Zellij。终端和 Windows Terminal 也使用该主题。
  Neovim 通过 0.12 内置的 `vim.pack` 使用官方 `catppuccin/nvim`，不引入第三方
  插件管理器。Neovim 0.11（Ubuntu 26.04）没有 `vim.pack`，保留默认配色。
- **包管理器优先** —— Ubuntu/WSL 用 apt，macOS 用 Homebrew，Windows 用 winget。
  只有发行版未打包的工具才回退到上游安装脚本。
- **能一个文件解决就不拆两个** —— 单一 fish 配置、单一 Starship 配置、单一 Git
  配置、单一 Neovim 配置。只有需要机器值或 OS 差异时才使用模板。
- **每个桌面只保留一个主终端** —— Windows 用 Windows Terminal（默认 PowerShell 7，
  另有 WSL2 Ubuntu），macOS 用 Ghostty。WezTerm 仅用于 WSL 会话。
  Ubuntu Server 和 WSL 在客户端终端里渲染。
- **Ubuntu 和 macOS 以 fish 为默认 shell**：负责安装、配置并设为登录 shell。
- **全平台 Emacs** —— 所有平台都安装 Emacs 和 Spacemacs（`~/.emacs.d`）。
- **每台机器一条命令** 恢复全部。

## 一条命令恢复

本仓库按 `github.com/best-cloud/dotfiles` 配置。若你 fork，需要更新
`bootstrap.sh.tmpl`、`bootstrap.ps1.tmpl` 和本文件中的 URL，然后运行
`scripts/render-bootstrap.sh` 重新生成入口脚本。

### Ubuntu Server、WSL2、macOS

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/best-cloud/dotfiles/main/bootstrap.sh)"
```

本地 checkout：

```sh
./bootstrap.sh
```

### Windows 11（PowerShell）

```powershell
irm https://raw.githubusercontent.com/best-cloud/dotfiles/main/bootstrap.ps1 | iex
```

本地 checkout：

```powershell
powershell -ExecutionPolicy Bypass -File .\bootstrap.ps1
```

两个 bootstrap 都会在需要时安装 chezmoi，然后执行 `chezmoi init --apply`。
chezmoi 优先来自 Homebrew 或 winget，Linux 上使用官方安装脚本（apt 不打包它）。
两个 bootstrap 在缺少 Git 时会先安装 Git（精简 Linux 镜像还会安装 `curl`），
因为第一次 `chezmoi init` 需要用 git 克隆本仓库。首次运行会提示一次姓名和邮箱
（用于 Git）以及是否安装可选应用，答案保存在
`~/.config/chezmoi/chezmoi.toml`。

Unix bootstrap 还接受 `--repo URL` 和 `--ref REF`（或环境变量
`CHEZMOI_REPO` / `CHEZMOI_REF`），Windows bootstrap 接受 `-Repo` 和 `-Ref`。
`--ref` 用于从克隆安装默认分支以外的分支或标签；如果未指定仓库覆盖且当前目录是
本地 checkout，则直接以该 checkout 为源，`--ref` 会被忽略。`--help` 打印 Unix 用法。
主机低于 Ubuntu 26.04 或 Windows 11 时，bootstrap 只警告并继续。macOS 上没有
apt 阶段，因此不会提示 sudo。

生成的配置还会记录 `sourceDir`。否则从本地 checkout 执行 bootstrap 后，后续
`chezmoi apply`/`chezmoi status` 会去默认源目录（`~/.local/share/chezmoi`）查找，
而该目录并不存在。

`bootstrap.sh` 会先询问一次 sudo 密码，避免 apt 阶段执行到一半停下。

在 WSL2 上，`bootstrap.sh` 还会把 `systemd=true` 合并到 `/etc/wsl.conf` 的
`[boot]` 段，保留文件其余部分（`[automount]`、`[interop]`、`[user]` 等），内容已
正确时跳过。WSL 只在发行版启动时读取该文件，因此之后要在 Windows 执行
`wsl --shutdown` 并重新打开 Ubuntu。重启前 WSL 可能仍没有 systemd，所以第一次
apt 阶段会临时使用 no-op `systemctl` 和 `policy-rc.d`（退出码 101），让
`openssh-server` 等包完成配置但不在 Windows 已占用的端口上启动服务；socket 和
service drop-in 在重启后生效。如果同一次 bootstrap 安装了 Ollama，重启后执行
`sudo systemctl enable --now ollama`（安装器写了 unit，但在 systemd 未运行时无法
启用）。

### 仓库 URL

bootstrap 使用 `https://github.com/best-cloud/dotfiles.git`。若 fork 或重命名
仓库，请更新 `bootstrap.sh.tmpl` 中的 `REPO`、`bootstrap.ps1.tmpl` 中的 `$Repo`
以及上面的 URL，然后运行 `scripts/render-bootstrap.sh`。

私有仓库需要确保新机器能认证 GitHub（SSH key 或 `gh auth login`），或通过
`CHEZMOI_REPO` 传入 SSH URL。

## 安装内容

| | Ubuntu / WSL2（apt） | macOS（Homebrew） | Windows 11（winget） |
|---|---|---|---|
| Shell / 提示符 | fish、starship | fish、starship | PowerShell 7、Starship |
| 核心 CLI | git、git-lfs、curl、wget、build-essential、unzip、zip、zstd、bsdextrautils（col） | git、git-lfs、wget | Git、Git LFS |
| 现代 CLI | ripgrep、fd-find、bat、eza、fzf、zoxide、jq、tree、htop、btop、tmux | ripgrep、fd、bat、eza、fzf、zoxide、jq、tree、htop、btop、tmux | ripgrep、fd、bat、eza、fzf、zoxide、jq |
| 文件管理器 | yazi（上游 musl 二进制）+ file、7zip、poppler-utils、resvg、ImageMagick、wl-clipboard、xclip | yazi + sevenzip、poppler、resvg、ImageMagick | yazi（`sxyazi.yazi`）+ 7-Zip、Poppler、resvg、ImageMagick（`file` 来自 Git for Windows） |
| 编辑器 / 复用器 | neovim、emacs、zellij | neovim、emacs、zellij、VS Code | Neovim、Emacs、Zellij、VS Code |
| 开发工具 | gh、direnv、uv、AWS CLI、AWS CDK、lazygit、delta、rclone、mosh、Blender | gh、direnv、uv、AWS CLI、AWS CDK、lazygit、delta、rclone、mosh、Blender、WeChat DevTools、Postman | gh、direnv、uv、AWS CLI、AWS CDK、lazygit、delta、rclone、Blender、Comfy Desktop、WeChat DevTools、Postman（mosh 通过 WSL） |
| 容器 | Ubuntu Server 用 Docker Engine（`docker.io`、`docker-compose-v2`、`docker-buildx`）；WSL2 通过 Docker Desktop | Docker Desktop | Docker Desktop |
| Node.js | fnm（上游安装脚本）+ Node.js LTS | fnm（Homebrew）+ Node.js LTS | fnm（winget）+ Node.js LTS |
| AI / Python 工具 | opencode、ruff、ollama | opencode、ruff、ollama | OpenCode、Ruff（ollama 通过 WSL） |
| 格式化 / 检查 | prettier、shfmt、shellcheck | prettier、shfmt、shellcheck | Prettier、shfmt、ShellCheck |
| 媒体 | ffmpeg（`ffmpeg`/`ffprobe`） | ffmpeg（`ffmpeg`/`ffprobe`） | Gyan.FFmpeg（官方构建） |
| 语言运行时 | lua（`lua5.4`） | lua | Lua（`DEVCOM.Lua`） |
| 可选日常应用 | 见下文（CLI 工具） | 见下文 | 见下文 |
| 终端 | —（客户端终端） | Ghostty | Windows Terminal、WezTerm |
| 远程访问 | openssh-server（Ubuntu Server 22，WSL 2222）、mosh | mosh | Windows OpenSSH Server（22），为 22 + WSL 2222/mosh 配置防火墙 |
| WSL2 / Ubuntu | —（原生） | — | Microsoft.WSL + 最新 Ubuntu LTS |
| 终端字体 | —（客户端终端） | JetBrainsMono Nerd Font | JetBrainsMono Nerd Font |
| 编辑器配置 | `~/.emacs.d` 中的 Spacemacs | `~/.emacs.d` 中的 Spacemacs | `%USERPROFILE%\.emacs.d` 中的 Spacemacs |

Windows 上的 OpenSSH Server 是 Windows 可选功能，而不是 winget 包。

Linux 安装脚本总是先检查 apt。发行版未打包某个工具时，回退到上游安装方式：
`starship`、`uv` 和 `fnm` 使用安装脚本，zellij 和 yazi 使用 GitHub Release
二进制，`ruff` 使用 `uv tool install`，prettier 使用 npm。Ollama 和 OpenCode
完全不在 apt 中，使用上游安装器。`eza`、`lazygit` 和 `git-delta` 在发行版提供时
从 apt 安装；否则脚本打印警告并继续，配置在缺少它们时仍可用（`core.pager` 回退到
`less`）。apt 批量安装失败时会逐个包重试，避免一个不可用的包阻塞其余包。

Ubuntu 26.04 不打包 `wslu`/`wslview`，因此 Linux 脚本不会尝试安装它。若你手动
安装 `wslu`，fish 会检测到 `wslview` 并设置 `BROWSER`，让 `gh auth login`、AWS SSO
和 `open` 类工具在 Windows 浏览器中打开链接。macOS 和 Windows 有自己的 URL 处理器。

`fd` 和 `bat` 来自 Ubuntu 的 `fd-find` 和 `bat` 包，二进制名是 `fdfind` 和
`batcat`。Linux 脚本把它们链接到 `~/.local/bin` 下的 `fd` 和 `bat`，让上游名称在
脚本、fzf、Emacs 和非 fish shell 中可用；fish 包装函数作为旧机器的回退保留。

`git-lfs` 在三个平台的列表中，其 clean/smudge filter 直接写在
`dot_gitconfig.tmpl` 中，而不是由 `git lfs install` 写入。这样 `chezmoi apply`
不会从托管的 `.gitconfig` 中删除 filter。包脚本会校验 `git-lfs`，缺失时让本次运行
失败，避免 LFS 仓库静默检出指针文件。

`git-delta` 是所有平台的 Git pager 和 `interactive.diffFilter`，使用 Catppuccin
Mocha 语法主题。`core.pager` 为 `delta || less -FRX`，因此 delta 安装失败的机器仍有
可用的分页器。

`bsdextrautils` 是 Linux 专有依赖：它提供 `col`，fish 的 `MANPAGER` 管道用它去掉
overstrike 控制符后再交给 `bat` 渲染 man 页。macOS 基础系统自带 `col`，Windows 不
托管 fish，因此 Homebrew 和 winget 列表中没有对应项。

Windows（`Docker.DockerDesktop`）和 macOS（`docker-desktop` cask）安装 Docker
Desktop。在 Windows 上它同时是 Windows 和 WSL2 Ubuntu 的引擎：Windows 安装脚本会
为 Ubuntu 启用 WSL 集成，WSL 里的 `docker` 和 `docker compose` 连接 Docker
Desktop，而不是第二个守护进程。集成会把 Linux 用户加入 `docker` 组并把
`/usr/bin/docker` 链接进发行版，因此在启用集成之前已经打开的 shell 仍保留旧组列表，
会报 `permission denied while trying to connect to the docker API at
unix:///var/run/docker.sock`；开新 shell（或 `wsl --shutdown` 后重开）即可，不要手动
加组。不要在 WSL2 中安装 Linux Docker Engine。macOS 上安装后启动一次 Docker
Desktop 以接受条款并启动引擎。

Ubuntu Server 从 apt 安装 Docker Engine（`docker.io`）以及 Compose v2 和 Buildx
插件（`docker-compose-v2`、`docker-buildx`）。安装脚本会启用并启动
`docker.service`，把登录用户加入 `docker` 组；组成员关系在新登录后生效。WSL2
通过 `/proc/version` 识别并跳过该分支。

OpenCode 不在 apt 中，Linux 脚本使用上游安装器并把启动器放到 `~/.opencode/bin`
（fish 已把该目录加入 `PATH`）。macOS 从上游 Homebrew tap
（`anomalyco/tap/opencode-v2`）安装，Windows 安装官方便携包 `Anomaly.OpenCode`。

Ubuntu 打包了 `mosh` 但没有 `ollama`（它只提供 `python3-ollama` 客户端库），因此
Linux 脚本用上游安装器 <https://ollama.com/install.sh> 安装 Ollama。该安装器需要
root，脚本在非 root 时通过 `sudo` 运行；它还需要 apt 列表中的 `zstd`。在没有
systemd 的 WSL 中二进制仍会安装，可用 `ollama serve` 启动。macOS 从 Homebrew 安装
两者（`mosh` 和 `ollama`）。Windows 有意不原生安装 Ollama，请使用 WSL2 Ubuntu
发行版中的 `ollama`。

mosh 在 Ubuntu Server 和 WSL（同一个 apt 包）以及 macOS 上安装。它没有原生
Windows 构建或 winget 包，因此 Windows 上通过 WSL2 Ubuntu 发行版使用：
`wsl mosh <host>`。

### VS Code

VS Code 是桌面客户端，因此不在 apt 列表中，也不安装在 WSL 里。macOS 从 Homebrew
安装 `visual-studio-code` cask，Windows 用 winget 安装
`Microsoft.VisualStudioCode`。在 WSL 中通过 Remote-WSL 扩展使用 Windows 版本：
Windows 安装器会把 `code` 放到 Windows `PATH`，WSL 会追加该 `PATH`，所以在发行版里
执行 `code .` 会在 Windows 侧打开该目录。

两个平台共用同一份用户设置，保存在 `dot_config/vscode/settings.json`，再应用到平台
路径（macOS 为 `~/Library/Application Support/Code/User/settings.json`，Windows 为
`%APPDATA%\Code\User\settings.json`）。设置选择 Catppuccin Mocha 主题和
JetBrainsMono Nerd Font，保持 LF 换行、去除行尾空白并关闭遥测。主题来自
`Catppuccin.catppuccin-vsc` 扩展，由
`run_onchange_after_57-vscode-catppuccin.sh.tmpl`（macOS）和
`run_onchange_after_57-vscode-catppuccin.ps1.tmpl`（Windows）在检测到 VS Code 时
安装；没有扩展时 VS Code 回退到默认配色。键位保持不托管，个人绑定在
`chezmoi apply` 后仍会保留。若扩展安装被跳过，执行
`code --install-extension Catppuccin.catppuccin-vsc`。

### SSH 与 mosh 访问

Windows 11 在默认 **22 端口** 运行内置 OpenSSH Server。
`run_onchange_after_35-windows-ssh.ps1.tmpl` 在需要时安装
`OpenSSH.Server~~~~0.0.1.0` 可选功能，把 `sshd` 设为自动启动并启动，然后在
`Any` 配置文件上创建 `Windows SSH (TCP 22)` 入站防火墙规则。它还把 OpenSSH 的
`DefaultShell` 注册表值设为无版本号的 `%ProgramFiles%\PowerShell\7` 目录下的
PowerShell 7（`pwsh.exe`），让 SSH 会话进入 PowerShell 7 而不是 `cmd.exe`。sshd
每次连接都会重新解析该路径，路径不存在就拒绝整个账号，所以这个值绝不能指向
`WindowsApps` 下带版本号的 Store/MSIX 目录，也不能指向 `WindowsApps` 的执行别名。
它把内置 `OpenSSH Authentication Agent` 服务设为自动并启动，因此
`~/.ssh/config` 中的 `AddKeysToAgent yes` 只需输入一次密码。安装可选功能和配置服务
需要提权 PowerShell。连接 Windows 主机：

```sh
ssh <windows-user>@<windows-lan-ip>
```

WSL2 Ubuntu 单独在 **2222 端口** 提供 SSH。Linux 包列表包含 `openssh-server`。
镜像网络共享 Windows 主机端口，因此 Windows OpenSSH 占用 22，`openssh-server` 的
postinst 无法在那里启动 `ssh.socket`。在 `openssh-server` 尚未配置完成时，包脚本
会用临时 `/usr/sbin/policy-rc.d`（退出 101，`invoke-rc.d` 和
`deb-systemd-invoke` 都遵守）运行 apt，并在安装前用 `dpkg --configure -a` 修复
上次运行留下的半配置包。随后 `run_onchange_after_45-wsl-ssh.sh.tmpl` 写入带
`Port 2222` 的 `/etc/ssh/sshd_config.d/00-chezmoi-wsl.conf`，并确保 socket 在下次
启动时启用。Ubuntu 26.04+ 从 `ssh.socket` 启动 SSH，所以脚本还会写入
`/etc/systemd/system/ssh.socket.d/zz-chezmoi-port.conf`，并在 systemd 运行时重启
`ssh.socket`（`zz-` 前缀让覆盖排在 systemd 生成的 `addresses.conf` 之后）。这面向
Ubuntu 26.04+ 并假设使用 systemd socket 激活。脚本在 Ubuntu Server 上是 no-op，
服务器保留正常 SSH 端口。2222 避免与通常占用 22 的 Windows OpenSSH 冲突。

Windows 侧，`dot_wslconfig` 设置 `networkingMode=mirrored`，让 WSL2 共享 Windows
主机的网络接口。它还在这台 64 GB / 24 线程的机器上为 WSL2 分配
`memory=52GB`、`processors=20` 和 `swap=16GB`，为 Chrome、微信等 Windows 桌面软件
留出约 12 GB 内存和 4 个线程，并在 `[experimental]` 下启用
`autoMemoryReclaim=gradual`，让 WSL2 释放的页缓存归还 Windows。WSL 只在发行版启动时
读取 `.wslconfig`，因此首次 apply 后要执行一次 `wsl --shutdown`。这次重启也会启动 systemd；如果 apply 时 systemd 未运行，
`ssh.socket` drop-in 会在此时生效。镜像网络和 Hyper-V 防火墙是 Windows 11 26H2+
支持基线的一部分。同一个 Windows 脚本会为 Windows 防火墙和 Hyper-V 防火墙分别创建
入站规则：

- TCP 2222 用于 SSH；
- UDP 60000-61000 用于 mosh。

两套规则都使用 `Any` 配置文件，因此在标记为 Public 的网络上也能工作。创建规则需要
提权 shell；非提权 apply 会警告并跳过。规则存在后，局域网内其他机器可以这样连接：

```sh
ssh <windows-user>@<windows-lan-ip>            # Windows sshd, port 22
ssh -p 2222 <wsl-user>@<windows-lan-ip>        # WSL2 sshd, port 2222
mosh --ssh='ssh -p 2222' <wsl-user>@<windows-lan-ip>
```

Windows 和 WSL2 能在同一局域网地址访问，是因为它们监听不同端口。mosh 先复用 2222
的 WSL SSH 连接，再切换到 UDP 端口。保持 Windows 22、WSL 2222；若移动某一侧，需要
同时更新 `run_onchange_after_35-windows-ssh.ps1.tmpl`、
`run_onchange_after_45-wsl-ssh.sh.tmpl` 和防火墙规则。

<a id="nodejs-prettier-and-linters"></a>

### Node.js、Prettier 与 linters

Node.js 从不通过 apt、Homebrew 或 winget 安装。每个平台都使用
[fnm](https://github.com/Schniz/fnm)：Linux 脚本用上游安装器安装到
`~/.local/share/fnm`（`--skip-shell`，安装器不会改 shell rc 文件），macOS 从
Homebrew 安装 `fnm`，Windows 用 winget 安装 `Schniz.fnm`。随后每个脚本执行
`fnm install --lts` 和 `fnm default lts-latest`，把当前 Node.js LTS 设为默认版本。

fnm 默认从 nodejs.org 下载 Node.js，所以每个平台都把 `FNM_NODE_DIST_MIRROR` 指向
TUNA 镜像（`https://mirrors.tuna.tsinghua.edu.cn/nodejs-release/`），与 apt 和
ELPA 使用的是同一个镜像。安装脚本在首次安装时设置它，fish 和 PowerShell profile
也会导出，让后续 `fnm install <version>` 使用它。若要对单条命令绕过镜像，在该 shell
中把变量设为 `https://nodejs.org/dist/`。

fish 运行 `fnm env --use-on-cd`，PowerShell profile 用 `--shell powershell` 做同样
的事。这会把默认 Node.js 和 npm 放到 `PATH`，并在含 `.node-version` 或 `.nvmrc`
的目录自动切换版本。`fnm install <version>`、`fnm use <version>` 和 `fnm list`
照常使用。

Prettier 在所有平台（包括 macOS）通过 npm 安装。它刻意不使用 Homebrew 的
`prettier` formula，因为该 formula 依赖 Homebrew 的 Node.js。Unix 前缀是
`~/.local`，无论当前 fnm 版本如何都在 `PATH` 上；Windows 使用常规的
`%APPDATA%\npm` 前缀，PowerShell profile 会把它加入 `PATH`。AWS CDK 使用相同前缀。
`shfmt` 和 `shellcheck` 来自 apt、Homebrew 和 winget，是 `scripts/check.sh` 使用的
检查工具。

### 可选日常应用

每个平台还可以安装一组个人可选应用。它们默认不装，因为并非每台机器都需要：
`chezmoi init` 会询问一次，默认否，答案保存在 `~/.config/chezmoi/chezmoi.toml` 的
`installOptionalApps` 中。在 `Install optional apps ... [y/N]` 提示处输入 `y`
（或 `yes`/`true`）安装列表，输入 `n`（或 `no`/`false`，或直接回车）跳过。

- Linux（uv + 上游安装器）：`deno`、`yt-dlp`。
- macOS（Homebrew formula 和 cask）：`deno`、`yt-dlp`，以及桌面 cask
  `1password`、`google-chrome`、`flclash`、`notion`、`onlyoffice`、`iina`、
  `wechat`、`neteasemusic`、`openvpn-connect`、`windows-app`。
- Windows（winget）：`DenoLand.Deno`、`yt-dlp.yt-dlp`，以及桌面包
  `AgileBits.1Password`、`Flow-Launcher.Flow-Launcher`、`Google.Chrome.EXE`、
  `chen08209.FlClash`、`Notion.Notion`、`ONLYOFFICE.DesktopEditors`、
  `Daum.PotPlayer`、`SumatraPDF.SumatraPDF`、`Tencent.WeChat.Universal`、
  `NetEase.CloudMusic`。

`ffmpeg`/`ffprobe` 是必需的开发工具，由主包列表安装：Ubuntu 和 macOS 使用
apt/Homebrew 的 `ffmpeg` 包，Windows 使用 `Gyan.FFmpeg`，即 ffmpeg.org 链接的
Gyan.dev 官方 Windows 构建，而不是 yt-dlp 的 `yt-dlp.FFmpeg` 发行包。两者都会把
`ffmpeg.exe` 和 `ffprobe.exe` 放到 `PATH`，因此装过旧包的机器应执行一次
`winget uninstall yt-dlp.FFmpeg`（安装脚本在它仍存在时会警告）。

`yt-dlp` 在每个平台都获得其强烈推荐的依赖：来自上述列表的 `ffmpeg`/`ffprobe`、
`yt-dlp-ejs`（Homebrew formula 和官方 Windows 可执行文件自带，Linux 通过 uv 的
`default` extra 安装）以及作为 JavaScript 运行时的 Deno。托管的
`~/.config/yt-dlp/config` 选择 Deno、允许 `ejs:npm` 远程组件，并按目录维护
`archive.txt` 下载归档；Windows 也使用 XDG 配置，因为 profile 设置了
`XDG_CONFIG_HOME`。

macOS 的 `flclash` cask 发布在 `chen08209/tap` tap 而不是 homebrew-cask，因此可选
脚本单独 tap 并安装它。Homebrew 7 在第三方 tap 被信任之前拒绝加载其中的 cask，
所以脚本在安装前运行 `brew trust --cask chen08209/tap/flclash`。

可选列表刻意与必装列表不重叠：不要把同一个包加到两个阶段。主安装脚本负责开发工具
和共享 CLI 工具；可选脚本负责个人应用（Linux 的可选列表只包含 CLI 工具，不包含
桌面 GUI 应用）。

要在已有机器的配置中启用，在 `~/.config/chezmoi/chezmoi.toml` 的 `[data]` 下添加
`installOptionalApps = true` 并运行 `chezmoi apply`；设为 false 可停止管理该列表。
`run_onchange_after_50-optional-apps.*` 只在值为 true 时运行。WeChat DevTools 和
Postman 属于开发工具，在 macOS 和 Windows 上无条件安装；Comfy Desktop 在 Windows 上无条件安装。

## Ubuntu 镜像（TUNA）

Ubuntu 和 WSL2 使用清华 TUNA 镜像
（<https://mirrors.tuna.tsinghua.edu.cn/help/ubuntu/>）作为 apt 源，包括 security
套件。`run_onchange_before_05-ubuntu-mirror.sh.tmpl` 在包脚本之前重写 deb822 源文件，
因此 bootstrap 中的每次 `apt-get update` 和安装都很快。

仓库面向当前 Ubuntu LTS（26.04+），使用
`/etc/apt/sources.list.d/ubuntu.sources`；文件不存在时脚本会创建：

- `arm64` 使用 `ubuntu-ports` 镜像，其他架构保留现有源。
- 原文件只备份一次为 `ubuntu.sources.orig`，其他文件中的第三方仓库不受影响。
- 不写入旧的 `/etc/apt/sources.list`。

TUNA 可能比官方 security 归档晚几分钟；生产机器若需要立即获得安全更新，可在脚本中
把 security 套件切回 `http://security.ubuntu.com/ubuntu`。

## PyPI、Homebrew 与 npm 镜像

apt 之外的包管理器也使用镜像。`PACKAGE-MANAGER-MIRRORS.md` 记录了各生态如何避免把
镜像写进 lockfile，包括当前使用的 uv proxy-index 方案。

- **uv / PyPI** —— `dot_config/uv/uv.toml`（Unix）声明规范的 `pypi` 索引和一个
  TUNA `[[proxy-index]]`，通过 `preview-features = ["proxy-index"]` 启用。本地
  uv 通过 `https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple` 和
  `/pypi/web/packages` 解析与下载，而 `uv.lock` 记录 `pypi.org` 和
  `files.pythonhosted.org`。CI 和没有这些用户级文件的机器直接使用 PyPI，因此同一份
  lock 到处都能安装。Windows 的 `AppData/Roaming/uv/uv.toml`（因为 uv 在那里忽略
  XDG）使用普通的默认 `[[index]]` 直接指向 TUNA 的 `/pypi/web/simple`：ComfyUI
  安装程序无法解析预览版 `proxy-index` 字段。不要在 Windows 文件中添加
  `preview-features` 或 `[[proxy-index]]`。这覆盖 `uv tool install`（ruff、yt-dlp）
  和 `uv pip`。proxy index 稳定后可移除 Unix 文件中的 `preview-features`。Linux
  分支的包脚本仍为 `ruff` 安装导出
  `UV_DEFAULT_INDEX`，因为 `run_onchange_before_` 脚本在配置文件应用之前运行；CI
  保留规范索引。
- **Homebrew** —— macOS 分支导出 `HOMEBREW_API_DOMAIN`
  （`https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api`）和
  `HOMEBREW_BOTTLE_DOMAIN`
  （`https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles`），macOS 的 fish 配置
  也会为交互式 shell 设置它们。因此 formula 元数据和 bottle 来自 TUNA 而不是 GitHub。
- **npm** —— TUNA 不再镜像 npm，因此本地 `npm install` 使用 npmmirror（阿里）：
  `npm_config_registry=https://registry.npmmirror.com/`。fish 和 PowerShell profile
  只在 `CI` 未设置或为 false 时设置它，安装脚本使用同样的判断；CI 保留
  `registry.npmjs.org`。两个 profile 还导出
  `npm_config_omit_lockfile_registry_resolved=true`，因此本地生成的
  `package-lock.json` 不含镜像 `resolved` URL，CI 可以从规范 registry 安装。registry
  保持为环境变量而不是托管的 `~/.npmrc`，以免覆盖 npm 自己的 `allow-scripts`
  允许列表（`@opencode/cli` 需要它）；可用
  `--registry=https://registry.npmjs.org/` 对单条命令覆盖。
- **Node.js** —— 见 [Node.js、Prettier 与 linters](#nodejs-prettier-and-linters)。

## Git、SSH 与共享开发配置

`dot_gitconfig.tmpl` 是所有平台唯一的 Git 配置。除了常用的 rebase/prune/
auto-setup-remote 默认值，它还配置：

- `delta` 作为 pager 和 `interactive.diffFilter`，带 `less` 回退和 Catppuccin
  Mocha 语法主题；
- 直接写入 LFS clean/smudge/process filter，使每个克隆无需运行 `git lfs install`
  即可使用 `git lfs`（运行也会被下一次 `chezmoi apply` 撤销）；
- Unix 上 `core.autocrlf=false`，Windows 上为 `input`，Windows 还有
  `longpaths=true`，让跨平台 checkout 保持 LF；
- `diff.algorithm=histogram`、`colorMoved=zebra`、`merge.conflictstyle=zdiff3`、
  `rerere`、`rebase.autoStash`、`column.ui=auto`，以及 `git undo`、`git wip`、
  `git root`、`git uncommit` 等短别名。

`dot_gitignore_global` 和 `dot_config/git/attributes` 通过 `core.excludesFile` 和
`core.attributesFile` 接入。忽略列表覆盖常见的 OS/编辑器/Python/Node/基础设施产物
（包括 `cdk.out/` 和 `.terraform/`）；attributes 文件保持工作树 LF 并标记常见二进制
格式。

`dot_ssh/config.tmpl` 应用一小组与主机无关的客户端策略：

- `AddKeysToAgent yes`、NAT/VPN 会话保活、hash known hosts；
- 在 OpenSSH 支持复用 的 Unix 上启用连接复用（`ControlMaster auto`、
  `ControlPath ~/.ssh/control-%C`、`ControlPersist 10m`）；
- `Host github.com` 配 `User git`，因此 `ssh github.com` 无需 URL 即可使用。

机器专属主机、跳板机和密钥放在 `~/.ssh/config.d/*.conf`，该目录最先被 include，
且刻意不托管。

### bat、eza、ripgrep、gh 与 lazygit

这些工具默认会去平台专属目录查找配置。托管的 fish 和 PowerShell 环境为三个操作系统
统一设置一个路径，因此每个工具只有一份配置文件：

| 工具 | 环境变量 | 托管文件 |
|---|---|---|
| bat | `BAT_CONFIG_PATH` | `dot_config/bat/config`（Catppuccin Mocha、行号） |
| eza | `EZA_CONFIG_DIR` | `dot_config/eza/theme.yml`（Catppuccin Mocha、mauve 强调色） |
| ripgrep | `RIPGREP_CONFIG_PATH` | `dot_config/ripgrep/config`（smart case、hidden、构建目录忽略） |
| GitHub CLI | `GH_CONFIG_DIR` | `dot_config/gh/config.yml`（SSH 协议、`gh pc/pv/co` 别名） |
| lazygit | `LG_CONFIG_FILE` | `dot_config/lazygit/config.yml`（Catppuccin 主题、Nerd Font v3） |

yazi 不在表中，因为 Unix 本来就读 `~/.config/yazi`；PowerShell profile 在 Windows
上把 `YAZI_CONFIG_HOME` 指向同一目录，并把 `YAZI_FILE_ONE` 指向 Git for Windows 的
`file.exe`（yazi 在 Windows 上检测文件类型必需）。它还因为 yazi 的压缩包预览会调用
`7zz` 或 `7z` 而把 `C:\Program Files\7-Zip` 加入 `PATH`，因为 7-Zip 安装器不会
自动添加该目录。

bat 通过 `less` 分页，而 Windows 不提供 `less`：Git for Windows 安装器只把
`Git\cmd` 加入 `PATH`，所以 `Git\usr\bin` 中的 `less.exe` 找不到，bat 会警告
`Pager 'less' not found, outputting to stdout instead`。因此 profile 会把这个目录
追加到 `PATH`（追加而非前置，已有条目仍然优先，MSYS 的 `find`/`sort`/`curl` 不会
覆盖 Windows 或 coreutils 版本），并且只在 `less` 确实可解析时设置
`PAGER=less`；这同时恢复 delta、`gh` 和交互式 `less` 的分页。

认证信息不进入仓库：`gh auth login` 写入 `~/.config/gh/hosts.yml`，chezmoi 不托管
该文件。

### 处处 Catppuccin Mocha

所有有官方 Catppuccin 移植的命令行工具都使用 Mocha 配色和 mauve 强调色，让提示符、
diff、语法高亮和 TUI 共享一套调色板：

| 工具 | 托管配置 |
|---|---|
| bat | `dot_config/bat/config`；Linux 另有 `dot_config/bat/themes/Catppuccin Mocha.tmTheme`，因为 Ubuntu 26.04 的 bat 是 0.25 |
| btop | `dot_config/btop/btop.conf` 加 `dot_config/btop/themes/catppuccin_mocha.theme` |
| delta | `dot_config/delta/themes/catppuccin.gitconfig`，由 `dot_gitconfig.tmpl` 通过 `features = catppuccin-mocha` 引入 |
| eza | `dot_config/eza/theme.yml`，通过 `EZA_CONFIG_DIR` 查找 |
| fish | `dot_config/fish/themes/catppuccin-mocha.theme`，用 `fish_config theme choose` 选择 |
| fzf | `FZF_DEFAULT_OPTS`，fish 和 PowerShell profile 完全一致 |
| lazygit | `dot_config/lazygit/config.yml` |
| Neovim | `dot_config/nvim/init.lua` 用 `vim.pack.add` 安装官方 `catppuccin/nvim` 并选择 `flavour = "mocha"`（Neovim 0.12+；0.11 没有 `vim.pack`，保留默认配色） |
| OpenCode | `dot_config/opencode/cli.json`（内置 `catppuccin` 主题；CLI 设置，不是 `opencode.json`） |
| PowerShell | `Documents/PowerShell/Modules/Catppuccin`（vendored 移植）提供 PSReadLine 和 `$PSStyle` 颜色 |
| Spacemacs | `dot_spacemacs`（来自 MELPA 的 `catppuccin-theme`，`catppuccin-flavor` 设为 `mocha`） |
| Starship | `dot_config/starship.toml`（`catppuccin_mocha` 调色板） |
| tmux | `dot_config/tmux/tmux.conf` 加克隆的 `catppuccin/tmux` 插件 |
| VS Code | `dot_config/vscode/settings.json`，由 macOS 和 Windows 用户设置引入；`run_onchange_after_57-vscode-catppuccin.*` 安装扩展 |
| yazi | `dot_config/yazi/theme.toml`（catppuccin/yazi，mauve 强调色）加 `dot_config/yazi/Catppuccin-mocha.tmTheme` 用于预览语法高亮；Windows profile 把 `YAZI_CONFIG_HOME` 指向它 |
| Zellij | `dot_config/zellij/config.kdl.tmpl`（内置主题） |

bat 主题、btop 主题、delta gitconfig、eza YAML、fish 主题、PowerShell 模块以及
yazi/bat 的 `.tmTheme` 文件均从上游 Catppuccin 移植逐字复制。`htop` 没有
Catppuccin 移植，保留自己的配色。

编辑器在平台允许时使用同一套调色板。Neovim 通过 0.12 内置插件管理器加载官方
`catppuccin/nvim`：`init.lua` 调用
`vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })`，
首次启动克隆到 `stdpath("data")/site/pack/core/opt/catppuccin`，之后复用该 checkout。
调用传入 `confirm = false`，启动不会因安装提示阻塞；失败（git 或网络不可用）时保留
Neovim 默认配色而不是启动失败。`vim.pack` 还会维护
`~/.config/nvim/nvim-pack-lock.json` 记录已安装版本；它属于机器状态，不托管。
Neovim 0.11 没有 `vim.pack`，Ubuntu 26.04 仍打包 0.11.6，因此 Linux 上 Neovim
有意保留默认配色，直到发行版升级到 0.12；macOS（Homebrew）和 Windows（winget）
运行 0.12，会应用主题。Spacemacs 在所有 OS 上使用官方 `catppuccin-theme`，与其他
layer 一样从 MELPA 安装，并在 `dotspacemacs/user-init` 中把 `catppuccin-flavor`
固定为 `mocha`。

### 编辑器与登录体验

`.editorconfig` 是仓库样式，也是 `dot_editorconfig.tmpl` 的来源，后者托管为
`~/.editorconfig`。目标文件保持 `root = true`，因此只在项目没有自带配置文件时生效。
它设置 UTF-8、LF、末尾换行、去除行尾空白、默认 4 空格、JS/TS/JSON/YAML/Lua 2 空格、
Go 和 Makefile 使用 Tab、Python 4/100，并保留 Markdown 行尾空格。

`empty_dot_hushlogin` 创建空的 `~/.hushlogin`，抑制 macOS 和 Ubuntu 的
“Last login” 提示。shell 问候语本身已清空。

## 仓库结构

```text
.
├── .chezmoi.toml.tmpl                  # 机器数据 + 提示（sourceDir、name、email、可选应用、OS 标记）
├── .chezmoiignore                      # OS 专属和仅仓库目标
├── .editorconfig                       # 仓库样式；由 dot_editorconfig.tmpl 引入
├── dot_editorconfig.tmpl               # 托管的 ~/.editorconfig
├── .gitattributes                      # 换行规则
├── .shellcheckrc                       # shellcheck 目标 shell
├── bootstrap.sh.tmpl / bootstrap.ps1.tmpl   # 一条命令入口模板
├── bootstrap.sh / bootstrap.ps1             # 生成的独立入口
├── scripts/
│   ├── check.sh                             # 本地或 CI 渲染 + lint 全部内容
│   ├── render-bootstrap.sh                  # 重新生成 bootstrap.sh/bootstrap.ps1
│   └── lib/                                 # 共享 shell/PowerShell 片段
├── .github/
│   ├── dependabot.yml                  # 保持 Actions 最新
│   └── workflows/ci.yml                # Linux + macOS + Windows 检查任务
├── dot_gitconfig.tmpl                  # 所有 OS 共用的 Git 配置（delta、LFS、别名）
├── dot_gitignore_global                # 全局忽略
├── empty_dot_hushlogin                 # 空 ~/.hushlogin（抑制登录横幅）
├── dot_ssh/config.tmpl                 # SSH keepalive、agent、复用
├── dot_wslconfig                       # Windows 专用 WSL2 网络与资源
├── dot_spacemacs                       # Spacemacs develop 配置 + TUNA ELPA + Catppuccin Mocha
├── dot_config/
│   ├── bat/
│   │   ├── config                      # 共享 bat 配置（BAT_CONFIG_PATH）
│   │   └── themes/Catppuccin Mocha.tmTheme  # 仅 Linux：bat 0.25 缺少该主题
│   ├── btop/
│   │   ├── btop.conf                   # 生成的默认值 + catppuccin_mocha
│   │   └── themes/catppuccin_mocha.theme
│   ├── delta/themes/catppuccin.gitconfig  # 所有 OS 的 delta feature
│   ├── eza/theme.yml                   # eza 主题（EZA_CONFIG_DIR）
│   ├── fish/
│   │   ├── config.fish.tmpl            # Ubuntu + macOS 共用 fish 配置
│   │   └── themes/catppuccin-mocha.theme
│   ├── gh/config.yml                   # 共享 gh 配置（GH_CONFIG_DIR）
│   ├── git/attributes                  # 全局 Git attributes
│   ├── lazygit/config.yml              # 共享 lazygit 配置（LG_CONFIG_FILE）
│   ├── opencode/cli.json               # OpenCode Catppuccin 主题
│   ├── ripgrep/config                  # 共享 rg 配置（RIPGREP_CONFIG_PATH）
│   ├── starship.toml                   # catppuccin-powerline preset + uv python_binary
│   ├── tmux/tmux.conf                  # catppuccin/tmux 插件
│   ├── zellij/config.kdl.tmpl          # 共享；Windows 用 ZELLIJ_CONFIG_DIR
│   ├── nvim/init.lua                   # 核心配置 + 通过 vim.pack 安装 catppuccin/nvim
│   ├── yt-dlp/config                   # 可选 yt-dlp/Deno/归档设置
│   ├── uv/uv.toml                      # uv 的 TUNA proxy index（Unix）
│   ├── vscode/settings.json            # 共享 VS Code 用户设置
│   ├── yazi/
│   │   ├── theme.toml                  # catppuccin/yazi Mocha（mauve 强调色）
│   │   └── Catppuccin-mocha.tmTheme    # 预览语法高亮
│   ├── wezterm/wezterm.lua             # WezTerm（备选），仅 WSL2 Ubuntu
│   └── ghostty/config.ghostty          # macOS 终端
├── AppData/
│   ├── Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/
│   │   └── LocalState/settings.json    # Windows Terminal，Catppuccin Mocha
│   ├── Roaming/Code/User/settings.json.tmpl   # VS Code 用户设置（Windows）
│   └── Roaming/uv/uv.toml              # uv 的 TUNA index（Windows，无 proxy-index）
├── Library/Application Support/Code/User/
│   └── settings.json.tmpl              # VS Code 用户设置（macOS）
├── Documents/
│   ├── PowerShell/
│   │   ├── Microsoft.PowerShell_profile.ps1.tmpl   # PowerShell 7
│   │   └── Modules/Catppuccin/                     # vendored catppuccin/powershell
│   └── WindowsPowerShell/
│       └── Microsoft.PowerShell_profile.ps1        # PS 5.1 shim
├── run_onchange_before_05-ubuntu-mirror.sh.tmpl       # TUNA apt 镜像
├── run_onchange_before_10-install-packages.sh.tmpl    # apt + Homebrew
├── run_onchange_before_10-install-packages.ps1.tmpl   # winget
├── run_onchange_after_20-default-shell.sh.tmpl        # chsh 到 fish
├── run_onchange_after_20-macos-defaults.sh.tmpl       # 关闭 NAS/USB 上的 .DS_Store
├── run_onchange_after_30-spacemacs.sh.tmpl            # 克隆 Spacemacs（Unix）
├── run_onchange_after_30-spacemacs.ps1.tmpl           # 克隆 Spacemacs（Windows）
├── run_onchange_after_35-windows-ssh.ps1.tmpl         # Windows OpenSSH 22，pwsh 7
├── run_onchange_after_40-wsl.ps1.tmpl                 # WSL2 + Ubuntu + 防火墙
├── run_onchange_after_42-docker-desktop.ps1.tmpl      # Docker Desktop + WSL 集成
├── run_onchange_after_45-wsl-ssh.sh.tmpl              # WSL2 sshd 2222
├── run_onchange_after_50-optional-apps.sh.tmpl        # 可选 macOS 应用
├── run_onchange_after_50-optional-apps-linux.sh.tmpl  # 可选 Linux CLI 应用
├── run_onchange_after_50-optional-apps.ps1.tmpl       # 可选 Windows 应用
├── run_onchange_after_55-bat-theme.sh.tmpl            # Ubuntu bat 的 Catppuccin 主题
├── run_onchange_after_56-tmux-catppuccin.sh.tmpl      # 克隆 Catppuccin tmux 插件
├── run_onchange_after_57-vscode-catppuccin.sh.tmpl    # Catppuccin VS Code 扩展（macOS）
├── run_onchange_after_57-vscode-catppuccin.ps1.tmpl   # Catppuccin VS Code 扩展（Windows）
└── run_onchange_after_60-opencode-port.sh.tmpl        # 固定 OpenCode 的 WSL 服务端口
```

## 脚本如何工作

安装脚本都是 `run_onchange_` 脚本：chezmoi 对渲染后的内容做哈希，只有内容变化时才
重新运行。把包加入列表、运行 `chezmoi apply`，它只安装该包（所有脚本都是幂等的）。

单次下载保持 best-effort，一个失败不会阻塞列表其余部分。但没有发行版包的工具
（fnm 安装的 Node.js、prettier、AWS CDK）以及 `git-lfs` 会在包脚本末尾校验：仍缺失
时脚本以非 0 退出，`chezmoi apply` 报错，chezmoi 下次 apply 会重跑脚本，而不是把
部分安装记为完成。apt 或 Homebrew 批量失败会逐包重试，避免一个不可用包掩盖其余包。

脚本本身也是模板。在错误的 OS 上会渲染为空白，chezmoi 会完全跳过空白脚本。这就是
`.ps1` 脚本可以和 Linux/macOS `.sh` 脚本放在同一仓库的原因。

共享 POSIX shell 和 PowerShell 辅助函数位于 `scripts/lib/`，通过 chezmoi 的
`include` 内联，因此每个渲染脚本自包含，而源码只有一份。`bootstrap.sh` 和
`bootstrap.ps1` 由 `scripts/render-bootstrap.sh` 从 `.tmpl` 生成；这样运行时独立，
又共享同一套辅助函数。修改模板或库后，运行渲染器和 `scripts/check.sh`。

要强制所有 `run_onchange_` 脚本重跑，删除其在 chezmoi 状态中的 entry。脚本哈希保存
在 `entryState` 中（当前 chezmoi 已不再使用旧的 `--bucket=scriptState`）：

```sh
chezmoi state dump   # 脚本条目的 "type" 为 "script"
chezmoi state delete --bucket=entryState --key="$HOME/10-install-packages.sh"
chezmoi apply
```

### 静态检查

`scripts/check.sh` 用临时 chezmoi 配置把所有模板渲染到临时目录，然后验证输出：

- shell 脚本的 `sh -n`、`shellcheck` 和 `shfmt`；
- fish 配置的 `fish -n`；
- `.ps1` 文件的 PowerShell 解析器检查，包括 `.ps1.tmpl` 的 Windows 分支
  （剥离 Go 模板包装并展开 include）；
- 配置文件的 JSON、TOML、YAML 和 Lua 解析，渲染后 Git 配置的 `git config`、SSH
  配置的 `ssh -G -F`，以及 `dot_spacemacs` 的 Emacs `check-parens`；
- 同步检查：`bootstrap.sh` 或 `bootstrap.ps1` 与模板渲染结果不一致时失败；
- 换行检查：Git 索引或工作树包含 CRLF 时失败（仓库只允许 LF；这正是 Windows
  checkout 上 `.shellcheckrc` 出问题的原因）。

缺少的可选工具会跳过，因此脚本在新机器上也有用。它先找 `python3` 再找 `python`，
并忽略损坏的 Microsoft Store 执行别名；Windows 上没有真实 Python 时，JSON 检查回退
到 `ConvertFrom-Json`。`.github/workflows/ci.yml` 在 Linux、macOS 和 Windows
（Git Bash）上安装工具并运行检查，在 Linux 上还会对 workflow 本身运行 `actionlint`。
Dependabot 保持 Actions 最新。提交前运行：

```sh
sh scripts/check.sh
```

修改 `bootstrap.sh.tmpl`、`bootstrap.ps1.tmpl` 或 `scripts/lib/` 下任何文件后，重新
生成独立入口并提交两个文件：

```sh
./scripts/render-bootstrap.sh
```

### 添加应用

1. 把包名加入
   `run_onchange_before_10-install-packages.sh.tmpl`（apt 和 Homebrew 列表）
   和/或 `run_onchange_before_10-install-packages.ps1.tmpl`（winget ID）。
   个人日常应用放入
   `run_onchange_after_50-optional-apps.sh.tmpl`（Homebrew）、
   `run_onchange_after_50-optional-apps-linux.sh.tmpl`（Linux CLI 工具）或
   `run_onchange_after_50-optional-apps.ps1.tmpl`（winget）；这些脚本仅在
   `installOptionalApps` 为 true 时运行。
2. 运行 `chezmoi apply`。
3. 提交并推送。

### 添加 dotfile

```sh
chezmoi add ~/.config/some-tool/config.toml
# 或需要模板时：
chezmoi add --template ~/.config/some-tool/config.toml
```

优先单文件。直接放到 `dot_config/tool/config.toml`；只有需要 OS 或机器值时才加
`.tmpl`。只有格式确实不同时才使用 `dot_config/tool/config.$(OS).toml` 这类分文件。

## fish 配置

`dot_config/fish/config.fish.tmpl` 是唯一托管的 fish 配置；
`dot_config/fish/themes/catppuccin-mocha.theme` 是托管主题。它会：

- 把 `~/.local/bin`、`~/.cargo/bin`、`~/.opencode/bin` 和 `~/.deno/bin` 加入
  `PATH`，Linux 上还有 `~/.local/share/fnm`，WSL2 上还有 `/usr/lib/wsl/lib`
  （用于 `nvidia-smi`）；
- 仅在 macOS 加载 Homebrew 的 `shellenv`，关闭 Homebrew 分析和环境提示，并把
  Homebrew 指向 TUNA API/bottle 镜像；
- 安装了 fnm 时初始化它（`fnm env --use-on-cd`）；
- 为 fish 选择 Catppuccin Mocha 主题并设置 Catppuccin 的 `FZF_DEFAULT_OPTS`；
- 导出 `BAT_CONFIG_PATH`、`EZA_CONFIG_DIR`、`RIPGREP_CONFIG_PATH`、
  `GH_CONFIG_DIR`、`LG_CONFIG_FILE` 和 `DO_NOT_TRACK`；
- 为 Ubuntu 的 `fdfind`/`batcat` 名称定义 `fd`/`bat` 包装函数，作为早于
  `~/.local/bin` 链接的机器的回退；
- 定义 `mkcd` 和 `reload`；
- 初始化 Starship、zoxide、fzf 和 direnv；
- 添加带守卫的缩写（`ls` → `eza`、`cat` → `bat`、`vi` → `nvim`、
  `e` → `emacs -nw`、`zj` → zellij、`o` → opencode、`gco`/`gsw`/`grb`/`gaa`/
  `gpush`/`gpull` 等 Git 缩写）；
- 存在 `~/.config/fish/local.fish` 时 source 它，用于机器本地调整。

PowerShell 7 profile 定义与 fish 相同的别名和缩写，让两个 shell 跨平台保持一致。
它还导出相同的共享配置路径、挂接 direnv，并在 fzf 安装时把 Ctrl+R/Ctrl+T 映射到
历史/文件选择器。5.1 shim 通过 dot-source 继承全部内容。因为 Windows OpenSSH 提供
`ssh` 和 `ssh-keygen` 但没有 Linux 的 `ssh-copy-id` 脚本，profile 提供了同参数的
`ssh-copy-id` 函数；PowerShell 参数名不区分大小写，因此 Linux 的 `-F` 写为
`-SshConfig`。

`run_onchange_after_20-default-shell.sh.tmpl` 在需要时把 fish 路径加入
`/etc/shells` 并运行 `chsh`。完成后注销重新登录（或执行 `exec fish`）。

Starship 配置是 `catppuccin-powerline` preset，提示符使用 Nerd Font 字形和
powerline 分隔符。在渲染终端的机器上安装 `JetBrainsMono Nerd Font`（Windows 和
macOS 包脚本会自动安装）；托管的 WezTerm 和 Ghostty 配置已选择它。如果只有裸 TTY
或没有 Nerd Font 的终端，可用回退 preset 重新生成：

```sh
starship preset no-nerd-font -o dot_config/starship.toml
```

Starship 升级后要应用 preset 变化：

```sh
starship preset catppuccin-powerline -o dot_config/starship.toml
```

重新生成会丢掉文件中的唯一本地覆盖：`[python]` 表把 `python_binary` 设为
`[['uv', 'run', '--no-python-downloads', '--no-project', 'python'], 'python3', 'python']`，
让提示符显示 uv 为当前目录解析的解释器，并在 uv 不在 `PATH` 时仍可用。重新生成后
请加回该覆盖。

## 终端

### Windows：Windows Terminal

`AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`
会应用到打包版 Windows Terminal 的设置文件。它会：

- 把 PowerShell 7 设为 `defaultProfile`（profile GUID
  `{574e775e-4f2a-5b96-ac1e-a2962a402336}`，来源
  `Windows.Terminal.PowershellCore`）；
- 添加运行 `wsl.exe -d Ubuntu --cd ~` 的 Ubuntu profile，并禁用自动生成的
  WSL/Azure/Visual Studio profile 源，让 profile 列表保持确定；
- 匹配托管的 WezTerm 字体和调色板：Catppuccin Mocha、JetBrainsMono Nerd Font
  medium 12 pt、刻意更高的 1.5 单元格高度、无 Acrylic、100% 不透明度（模糊效果
  不好看）、单标签时隐藏标签行、100k 行回滚和 160x44 初始窗口；
- 内置从 <https://github.com/catppuccin/windows-terminal> 逐字复制的
  `Catppuccin Mocha` 配色方案和终端主题（`mocha.json` 和 `mochaTheme.json`）。

Windows Terminal 在启动时读取该文件；`chezmoi apply` 修改后按 Ctrl+Shift+Comma
打开 JSON 或重启应用。路径位于 `%LOCALAPPDATA%` 下，不受 `Documents` 重定向影响。

### Windows：WezTerm（仅 WSL）

`dot_config/wezterm/wezterm.lua` 应用到 `~/.config/wezterm/wezterm.lua`。它把
`WSL:Ubuntu` 设为默认 domain，不定义 PowerShell 或 cmd 启动菜单项。如果
`wsl --list --quiet` 显示其他名称（例如 `Ubuntu-24.04`），修改配置中的
`distribution`。

配置使用 WebGpu 前端、高性能 GPU 偏好、120 fps 上限和 100k 行回滚，针对 100% 缩放的
2K 屏幕。窗口完全不透明：刻意不设置 `win32_system_backdrop` 和
`window_background_opacity`，因为 Acrylic/Mica 背景路径在 Windows 上与 NVIDIA
驱动存在兼容问题。WezTerm 会先检查 `~/.config/wezterm/wezterm.lua` 再检查
`~/.wezterm.lua`，因此旧的非托管 `~/.wezterm.lua` 会被忽略，可以删除。

### macOS：Ghostty

Homebrew 安装 `ghostty` cask，`dot_config/ghostty/config.ghostty` 应用到
`~/.config/ghostty/config.ghostty`。Ghostty 1.2.3+ 优先使用该名称；`config` 只是
1.2.3 之前的回退，且 Ghostty 会在其后加载。它使用与 WezTerm 相同的 JetBrainsMono
Nerd Font Medium 和 Catppuccin Mocha，单元格略高、内边距匹配，但字号 14 pt（大于
WezTerm 为 2K Windows 屏幕设置的 12 pt），并使用 92% 不透明度和模糊背景，而 WezTerm
保持不透明。窗口装饰、初始窗口尺寸和 macOS 窗口行为交给 Ghostty，而不是模仿
WezTerm 的 Windows 风格装饰。它使用 fish shell 集成；远程 terminfo 要求见下一节。
只有左 Option 键作为 Alt，Alt+Left/Right 不绑定，留给 shell 做按词移动。在
Ghostty 内用 Cmd+Shift+Comma 重新加载；`ghostty +list-themes` 和
`ghostty +list-fonts` 显示机器上可用的名称。

### 远程主机与 `xterm-ghostty` terminfo

Ghostty 设置 `TERM=xterm-ghostty`，因此每个远程主机的 terminfo 数据库都需要该条目。
`ssh-terminfo` 用 `tic` 在远程安装，`ssh-env` 在安装失败时把 `TERM` 改写为
`xterm-256color`；两者都在 shell 集成里，因此只对从加载了集成的 shell 启动的 `ssh`
生效。两者都未生效时，tmux 会报
`missing or unsuitable terminal: xterm-ghostty`，curses 程序和 readline 会退化为
dumb-terminal 行为，Delete 和方向键失效。

下面的步骤适用于自动安装无法工作的任何主机；Synology NAS 是当前示例。

**SOP：`missing or unsuitable terminal: xterm-ghostty`**

1. **确认包装函数生效。** 在运行 `ssh` 的 Ghostty 标签页中，`type ssh` 必须输出
   `ssh is a function`。如果输出路径，说明 shell 早于托管的
   `shell-integration-features`：运行 `chezmoi apply` 并开新标签页。
2. **重连并读取第一行。** 出现
   `Setting up xterm-ghostty terminfo on <user>@<host>...` 且没有警告，说明
   Ghostty 已安装；跳到第 5 步。出现
   `Warning: failed to install terminfo: InstallFailed` 说明远程 ssh `PATH` 中没有
   可用的 `tic`；继续。
3. **检查远程如何解析 terminfo。**

   ```sh
   ssh <remote-host> 'echo TERM=$TERM; echo TERMINFO=${TERMINFO-unset}; command -v tic'
   ```

   已设置的 `TERMINFO` 会覆盖 ncurses 和 tmux 的 `~/.terminfo` 与
   `TERMINFO_DIRS`，因此要安装到该目录（通常是 `/usr/share/terminfo`）。如果它
   未设置且存在 `tic`，第 2 步的自动安装只需要可用的 `PATH`；否则按第 4 步手动安装。
4. **系统级安装编译好的条目。** 不需要 `tic`。用流式传输而不是 `scp`，因为后者在
   没有 SFTP 服务的主机上会失败（Synology DSM）。如果第 3 步得到的不是
   `/usr/share/terminfo`，替换下面的目录：

   ```sh
   ssh <remote-host> 'cat > /tmp/xterm-ghostty' \
     < /Applications/Ghostty.app/Contents/Resources/terminfo/78/xterm-ghostty
   ssh -t <remote-host> 'sudo install -D -m 644 -o root -g root \
     /tmp/xterm-ghostty /usr/share/terminfo/x/xterm-ghostty'
   ```

5. **在没有覆盖的登录 shell 中验证。** `clear` 和 `toe` 会实际使用远程 ncurses，
   tmux 也在其中启动：

   ```sh
   env -u TERMINFO -u TERMINFO_DIRS TERM=xterm-ghostty bash -l -c '
     clear && echo clear ok
     toe -a | grep -i ghostty   # DSM: /var/packages/synocli-net/target/bin/toe
     tmux new -d -s t && tmux kill-server && echo tmux ok'
   ```

6. **缓存主机。** 在主机被缓存之前，Ghostty 每次连接都会重试这个不可能成功的安装，
   而每次重试都会强制回退到 `xterm-256color`。缓存键是 Ghostty 打印的
   `user@host`（非 22 端口时还有 `:port`），不是 ssh 别名：

   ```sh
   ghostty +ssh-cache --add=<remote-user>@<remote-ip>
   ghostty +ssh-cache              # 列出条目及其年龄
   ```

`<remote-host>`、`<remote-user>` 和 `<remote-ip>` 代表 ssh 别名、账号和地址；真实值
不进入本仓库，放在 chezmoi 不托管的 `~/.ssh/config.d/`。

**示例：Synology NAS**

DSM 没有 `tic` 或 `infocmp`；`synocli-net` 的副本位于
`/var/packages/synocli-net/target/bin`，不在 ssh 命令看到的 `PATH` 中。即使 `tic`
可用也无济于事：Ghostty 安装到 `~/.terminfo`，而 DSM 的 `/etc/profile` 导出
`TERMINFO=/usr/share/terminfo`，它会覆盖 ncurses 和 tmux 中的 `~/.terminfo` 与
`TERMINFO_DIRS`。`synocli-net` 的 tmux 链接自己的 ncurses 6.6，编译默认目录为
`/var/packages/synocli-net/target/share/terminfo`，但它仍会找到
`/usr/share/terminfo`，因此一份副本同时覆盖两者。`/lib/terminfo` 和
`/usr/lib/terminfo` 是指向 `/usr/share/terminfo` 的符号链接，其 tmux 内部报告
`screen`，因为 DSM 没有 `tmux-256color`。NAS 账号属于 DSM `administrators` 组，
因此 `sudo` 使用它自己的密码。

**维护**

- 会重置 `/usr` 的更新（DSM 升级会）会删除条目：重新执行第 4 步。
- Ghostty 升级可能改变内置条目：用第 4 步重新复制。缓存条目仍然有效，因为主机仍有
  terminfo 条目。
- 不要留下 `~/.terminfo` 副本或 `TERMINFO_DIRS` 行作为“备份”：设置了 `TERMINFO`
  的主机会让两者对所有程序不可见，这正是最初诊断混乱的原因。

### macOS：NAS 与 USB 元数据

`run_onchange_after_20-macos-defaults.sh.tmpl` 设置用户级
`com.apple.desktopservices` 键 `DSDontWriteNetworkStores` 和
`DSDontWriteUSBStores`，让 Finder 停止在网络共享（SMB/AFP/NAS）和可移动介质
（USB 盘、SD 卡）上写 `.DS_Store`。脚本只在值变化时重启 Finder，否则是 no-op。

这些设置是预防性的：已有的 `.DS_Store` 和 AppleDouble `._*` 文件会保留到手动删除。
清理已挂载卷：

```sh
find /Volumes/<name> \( -name .DS_Store -o -name '._*' \) -delete
```

命令行复制到 FAT/exFAT 介质时仍可能产生 AppleDouble `._*` 文件；需要时使用
`ditto --norsrc --noextattr` 或 `rsync --exclude='._*'`。

## Windows 注意事项

- 在 Windows 本身运行 `bootstrap.ps1`，不要在 WSL 里运行，这样 winget 应用和
  PowerShell profile 才会应用。如果 winget 策略要求机器级安装，从提权 PowerShell
  运行；用户级安装普通窗口即可。Windows OpenSSH Server 可选功能、服务和防火墙规则
  也需要提权窗口。
- PowerShell 7 profile 模板是
  `Documents/PowerShell/Microsoft.PowerShell_profile.ps1.tmpl`。Windows PowerShell
  5.1 使用不同路径，因此 `Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1`
  是一个 dot-source PS7 profile 的小 shim。shim 同时检查 shell 的 `Documents` 文件夹
  和 `%USERPROFILE%\Documents`，因此 OneDrive 重定向仍可用。
- profile 把 `XDG_CONFIG_HOME`、`XDG_DATA_HOME`、`XDG_STATE_HOME` 和
  `XDG_CACHE_HOME` 设为 home 下的 Unix 风格位置。这让 Neovim、Starship、Zellij 和
  WezTerm 使用与 Linux/macOS 相同的托管配置，而不是在 `%LOCALAPPDATA%` 中重复。
  Zellij 在 Windows 忽略 `XDG_CONFIG_HOME`，所以 profile 还设置
  `ZELLIJ_CONFIG_DIR`。yazi 读取 `%APPDATA%\yazi\config`，因此把
  `YAZI_CONFIG_HOME` 指向 `~/.config/yazi`；profile 还把 `YAZI_FILE_ONE` 设为
  Git for Windows 的 `usr\bin\file.exe`（yazi 在 Windows 唯一支持的 `file(1)`
  提供者），并把 `C:\Program Files\7-Zip` 加入 `PATH`，让 yazi 的压缩包预览找到
  `7z`（7-Zip 安装器不会添加它）。
- profile 还把 `BAT_CONFIG_PATH`、`EZA_CONFIG_DIR`、`RIPGREP_CONFIG_PATH`、
  `GH_CONFIG_DIR`、`LG_CONFIG_FILE` 和 `YAZI_CONFIG_HOME` 指向共享的 `~/.config`
  文件，把 Git for Windows 的 `usr\bin` 追加到 `PATH` 并设置 `PAGER=less`，让 bat、
  delta 和 `gh` 可以分页；导出 `FZF_DEFAULT_OPTS`、`DO_NOT_TRACK` 和
  `POWERSHELL_TELEMETRY_OPTOUT`；导入 vendored Catppuccin 模块用于 PSReadLine 和
  `$PSStyle` 颜色；在安装 direnv 时挂接它；把 Ctrl+R/Ctrl+T 映射到 fzf 历史/文件
  选择器。它强制重定向输出和原生命令管道使用 UTF-8，避免 PowerShell 5.1 写出
  UTF-16 文件。
- profile 在 PowerShell 7 下把 `SHELL` 设为 `pwsh`，在 Windows PowerShell 5.1 下
  设为 `powershell`，让 Zellij 面板启动 PowerShell 而不是回退到 `cmd.exe`。5.1
  shim dot-source PS7 profile，版本检查让每个 shell 指向自己。
- PowerShell 7 是 winget 唯一不安装的包：`Microsoft.PowerShell` 这个 ID 解析到
  `msixbundle`，其安装目录名带版本号，下次更新就会让所有缓存了该路径的地方失效。
  包脚本改为把官方 win-x64 zip（校验和验证）解压到
  `%ProgramFiles%\PowerShell\7` 并加入用户 `PATH`；从提权窗口运行
  `pwsh -File scripts/update-powershell.ps1` 可把现有安装升到最新版本。脚本本身
  兼容 Windows PowerShell 5.1，以防 chezmoi 在它下面启动。
- Nerd Font 是机器级 MSI，因此要从提权窗口安装。托管的 Windows Terminal 和 WezTerm
  配置都选择 `JetBrainsMono Nerd Font`。
- Windows Terminal 是默认 Windows 客户端并打开 PowerShell 7；其托管设置位于
  `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState`。
  它选择即复制、去除格式、粘贴时裁剪空白、保持默认等宽标签，并使用 1.5 单元格高度
  （手动调整；WezTerm 保留自己的 1.1 行高）。WezTerm 仍安装作为仅 WSL 会话的备选，
  直接打开 WSL2。
- `run_onchange_after_35-windows-ssh.ps1.tmpl` 在 22 端口启用内置 Windows OpenSSH
  Server：安装 `OpenSSH.Server` 可选功能，把 `sshd` 服务设为自动并启动，为 `Any`
  配置文件添加 `Windows SSH (TCP 22)` 入站防火墙规则，并把 `DefaultShell` 指向
  PowerShell 7（`pwsh.exe`）。需要提权 shell。WSL2 保持 2222，因此两者可在同一
  局域网地址访问。
- `run_onchange_after_40-wsl.ps1.tmpl` 把 WSL2 设为默认版本，并在缺失时注册
  `Ubuntu` 发行版。首次启用可选 Windows 功能的 `wsl --install` 需要提权 shell，
  有时需要重启；非提权时脚本打印准确命令并干净退出。注册后启动一次 Ubuntu 以创建
  Linux 用户。
- `run_onchange_after_42-docker-desktop.ps1.tmpl` 为 `Ubuntu` 发行版打开 Docker
  Desktop 的 WSL 集成。winget 使用的 `--quiet` 安装不会做这件事：当
  `%APPDATA%\Docker\settings-store.json` 中没有 `IntegratedWslDistros` 条目时，
  Docker Desktop 4.100 会让发行版没有 `/usr/bin/docker`，`docker` 报
  `command not found`。脚本把 `Ubuntu` 加入该列表（只需要这个键；Docker Desktop
  会保留自己的默认值并自行写入 `EngineTypeWindows`），启动 Docker Desktop 并等待
  引擎就绪，只在列表确实需要变化时停止 Docker Desktop。登录自动启动来自安装器的
  `HKCU\...\Run` 条目，而不是 `AutoStart` 设置。不要在 WSL2 中安装 Linux Docker
  Engine：发行版里的 `docker` 和 `docker compose` 由 Docker Desktop 注入。
- 托管的 `~/.wslconfig` 保持 `networkingMode=mirrored` 和 `firewall=true`，并把
  这台 64 GB / 24 线程机器的大部分资源分配给 WSL2：`memory=52GB`、
  `processors=20`、`swap=16GB`，为 Chrome、微信等 Windows 桌面软件留出约
  12 GB 内存和 4 个线程。`[experimental]` 设置 `autoMemoryReclaim=gradual`，
  让 WSL2 释放的页缓存归还 Windows。它有意不设置 VHD 上限；DNS tunneling 和
  自动代理转发也省略，因为 VPN 在路由器上而不是 Windows 上。同一个脚本为 SSH
  TCP 2222 和 mosh UDP 60000-61000 创建 Windows 防火墙和 Hyper-V 防火墙规则。
  首次 apply 后运行 `wsl --shutdown`，让 WSL 读取新设置；从提权 shell 创建规则。
- 也要在 WSL 发行版内运行 `bootstrap.sh`；两侧是独立的 chezmoi 安装。

## Emacs 与 Spacemacs

所有平台都安装 Emacs（apt 或 Homebrew 的 `emacs`，winget 的 `GNU.Emacs`）。
`run_onchange_after_30-spacemacs.*` 在首次 apply 时把 Spacemacs `develop` 分支克隆到
`~/.emacs.d`；已有 checkout 不会被切换或覆盖，因为 Spacemacs 自己更新
（`SPC f e U`）。

`dot_spacemacs` 是上游 develop `.spacemacs` 模板加上
<https://mirrors.tuna.tsinghua.edu.cn/help/elpa/> develop 小节的 TUNA ELPA 片段。
它把 `configuration-layer-elpa-archives` 设为 `melpa-cn`、`org-cn` 和 `gnu-cn`
镜像，并加上 `nongnu-cn`，因为 Spacemacs 的 lock 文件也使用 NonGNU ELPA，org layer
需要从那里获取 `org-contrib`。保留 `org-cn` 是为了匹配公开片段，尽管 TUNA 的 org
镜像当前提供 orgmode.org 网站、`archive-contents` 返回 404；在镜像修复前启动警告
无碍。macOS 还安装 `gnu-tar`（Homebrew 的 `gtar`），因为 quelpa 比系统 BSD tar
更喜欢它。GUI 默认字体是 JetBrainsMono NF 12 pt medium，mode-line 主题使用
`:separator-scale 1.1` 匹配托管的 WezTerm profile。首次启动 Emacs 会通过镜像下载
Spacemacs 包，因此需要一次网络访问。请编辑仓库中的副本而不是 `~/.spacemacs`；Emacs
在文件末尾追加的值会被下一次 `chezmoi apply` 还原。

启用的 layer 覆盖编辑与导航（`auto-completion`、`better-defaults`、`git`、`helm`、
`multiple-cursors`、`syntax-checking`、`treemacs`、`version-control`）以及常见语言
`python`、`javascript`、`typescript`、`html`（也处理 CSS/SCSS/Less）、`yaml`、
`json`、`lua`、`markdown`、`org`、`shell-scripts`、`toml` 和 `windows-scripts`
（批处理和 PowerShell）。启用 `tern` 和 `tide` 工具层是因为 `javascript` layer 默认
使用 tern 后端、`typescript` layer 默认使用 tide；没有它们，首次打开 JavaScript 或
TypeScript 文件时 Emacs 会报告缺少后端。`tide` 自带 `tsserver`，不需要额外 npm
安装；`tern` layer 在 `tern` 二进制不在 `PATH` 时保持惰性。Python 是唯一保存时
格式化的语言：

- `syntax-checking` 运行 Flycheck，`ruff` 在 `PATH` 上时优先使用内置的
  `python-ruff` checker（Flycheck 39+）。
- `lua` layer 使用纯 Emacs 的 `lua-mode` 后端，Flycheck 内置 `lua` checker 用
  `luac -p` 做语法检查。因此每个平台都安装 Lua（apt 的 `lua5.4`、Homebrew 的
  `lua`、winget 的 `DEVCOM.Lua`）；Ubuntu 提供 `lua5.4`/`luac5.4`，包脚本把它们
  链接为 `~/.local/bin` 下的 `lua`/`luac`。
- Python layer 配置为 `python-formatter 'ruff` 和 `python-format-on-save t`。
  Spacemacs 用 `ruff-format` 包处理保存钩子和当前缓冲区的 `SPC m =`。
- 其他语言没有保存时格式化，也没有在 `dotspacemacs/user-config` 中接入格式化器。
  `prettier`、`shfmt` 和 `shellcheck` 仍由包脚本安装，但只作为 CLI 工具；
  Spacemacs 不调用它们。
- `dotspacemacs/user-init` 在包加载前把 Homebrew 目录加入 `exec-path`，让 quelpa
  使用 `gtar` 而不是 macOS 的 BSD tar；BSD tar 会加入 AppleDouble `._*` 成员，
  破坏 `code-review` 构建。
- `dotspacemacs/user-config` 把 `~/.local/bin`、macOS 的 Homebrew 目录和 Windows
  的 WinGet/npm 目录加入 `exec-path`，让 GUI Emacs 找到 `ruff` 和 `opencode`。
  `dotspacemacs/user-init` 还会在访问命令行文件之前加入 fnm 的默认 Node.js 别名，
  让 tide 自带的 `tsserver` 在直接打开 .js 或 .ts 文件时也能运行。

Windows 上脚本还会在没有定义 `HOME` 时把用户级 `HOME` 设为 `%USERPROFILE%`。否则
Emacs 使用 `%APPDATA%\Roaming` 作为 `~`，会找不到 `~/.emacs.d` 和托管的 dotfiles。
PowerShell profile 会把该值同步到当前会话；首次 apply 后开新 shell（或注销）让 GUI
Emacs 读取到它。

GNU Emacs 安装器不会把带版本号的 `C:\Program Files\Emacs\emacs-*\bin` 目录加入
`PATH`。PowerShell profile 解析最新安装版本并前置其 `bin` 目录，因此终端会话可以
使用 `emacs`、`emacsclient` 和 `etags`，又不会固定版本导致下次 Emacs 升级失效。
`e` 缩写打开 `emacs -nw`，与 fish 一致。

## 机器专属值

模板数据位于 `.chezmoi.toml.tmpl`：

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

可在任意模板中使用，例如：

```fish
{{ if .isWSL }}set -gx BROWSER wslview{{ end }}
```

必须按机器区分的值，添加 `promptStringOnce` 条目并在相关模板中使用。能用一个条件行
解决时，避免拆成多个 dotfile。

## 安全地测试改动

把全部内容渲染到临时目录，不运行脚本、不碰 home：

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

渲染单个模板：

```sh
chezmoi execute-template --source . < dot_config/fish/config.fish.tmpl > /tmp/config.fish
fish -n /tmp/config.fish     # 语法检查
```

Windows PowerShell 5.1 不支持 `<` 重定向，因此使用
`Get-Content -Raw dot_config/fish/config.fish.tmpl | chezmoi execute-template --source .`。
`sh scripts/check.sh` 一步渲染并检查所有模板。

要在一台机器上渲染其他操作系统的分支，覆盖脚本读取的模板数据：

```sh
chezmoi execute-template \
  --override-data '{"chezmoi":{"os":"linux"},"isWSL":true,"isMacOS":false,"isWindows":false}' \
  --source . < run_onchange_before_10-install-packages.sh.tmpl | sh -n
```

其他分支使用 `"os":"darwin"` 配 `isMacOS`，或 `"os":"windows"` 配 `isWindows`。
CI 通过在三个 runner 上运行检查来完成同样的事。

查看 chezmoi 托管内容和将要发生的改动：

```sh
chezmoi status
chezmoi diff
chezmoi managed
chezmoi verify
```

## 故障排查

- **`chsh` 要求密码 / 失败** —— 重新运行 `chezmoi apply`。在精简服务器上确认 sudo
  已为你的用户配置。
- **列表中的 winget 包安装失败** —— ID 偶尔会变。运行 `winget search <name>`，
  更新列表后重新 `chezmoi apply`。
- **全新 Windows 上 winget 报
  `Unrecognized command: '...\winget.exe'`** —— 已知的 winget 竞态，命令连续执行时
  出现。脚本会自动重试；仍失败时运行 `winget source update` 后重新 apply。
- **可选应用没有安装** —— 检查 `~/.config/chezmoi/chezmoi.toml` 的 `[data]` 下是否
  有 `installOptionalApps = true`；为 false 时 `50-optional-apps` 脚本渲染为空并被
  跳过。
- **WSL 设置后 fish 不是默认 shell** —— 关闭终端再打开。WSL 从 `/etc/passwd` 读取
  登录 shell，`chsh` 会更新它。
- **新 Mac 上没有 Homebrew** —— macOS 脚本会自动安装；可能提示安装 Xcode Command
  Line Tools。
- **`scripts/check.sh` 报告 CRLF 换行** —— 仓库只允许 LF。提交或暂存本地改动后
  规范化 checkout：`git add --renormalize . && git checkout -- .`。只设置
  `core.autocrlf=true` 不够：`.gitattributes` 为所有文本文件设置 `eol=lf`，这正是
  POSIX 脚本和 `.shellcheckrc` 在 Windows 上可用的原因。
- **`chezmoi` 询问是否覆盖 `.gitconfig`** —— 某个包安装器（通常是 Windows 的
  Git LFS）在上次 apply 后编辑了它。托管配置已包含 LFS clean/smudge/process
  filter，接受 chezmoi 的版本是安全的；使用 `chezmoi apply --force` 或回答 yes。
- **`direnv` 在 Windows PowerShell 5.1 中报错** —— 该钩子要求 PowerShell 7.2+，
  因此 profile 只在 7.2+ 加载。若错误仍在，5.1 profile 是旧的；运行
  `chezmoi apply` 并打开新的 PowerShell 窗口。
- **编辑脚本后没有重跑** —— 只有渲染内容变化才会触发 `run_onchange_`。按上文删除
  脚本的 `entryState` 键强制运行。
- **Starship 报 `Unknown key: jj_bookmark`** —— 托管 preset 要求 Starship >=
  1.27.0。安装脚本会把 Ubuntu 打包的 1.22.1 升级到 `~/.local/bin`；若警告仍在，
  确认 `command -v starship` 指向 `~/.local/bin/starship` 并重新 `chezmoi apply`。
- **`node`/`npm` 缺失或版本错误** —— 所有平台的 Node.js 都来自 fnm。fnm 下载失败
  时，`chezmoi apply` 会以 `still missing after this run: node` 结束，安装脚本会在
  下次 apply 重跑。fnm 已使用 TUNA 镜像（`FNM_NODE_DIST_MIRROR`，见上文）；若镜像
  也不可达，修复网络或手动运行 `fnm list`、`fnm install --lts` 和
  `fnm default lts-latest`，然后开新 shell（fish 和 PowerShell profile 会 source
  `fnm env --use-on-cd`）。如果机器之前用 apt、Homebrew 或 winget 安装过 Node.js，
  移除它（`sudo apt-get remove nodejs npm`、`brew uninstall node prettier` 或
  `winget uninstall OpenJS.NodeJS.LTS`），让 fnm 版本生效。
- **`yt-dlp` 警告没有 JavaScript 运行时** —— 可选应用会安装 Deno，
  `~/.config/yt-dlp/config` 设置 `--js-runtimes deno`。检查 `deno --version`；
  Linux 上官方安装器把它放在 `~/.deno/bin`，fish 会把该目录加入 `PATH`。
- **Git 输出没有颜色或 `git diff` 报 delta 错误** —— 托管 `core.pager` 是
  `delta || less -FRX`，缺少 delta 时回退到 less。安装它
  （`sudo apt-get install git-delta`、`brew install git-delta` 或
  `winget install dandavison.delta`）并重新 `chezmoi apply`。如果 delta 运行但
  Catppuccin 主题未知，升级 delta；配置仍可用 delta 内置默认主题。
- **LFS 仓库检出指针文件** —— `git lfs version` 必须成功。filter 已在
  `~/.gitconfig`；不要运行 `git lfs install`（chezmoi 会还原托管文件并删除其修改）。
  Windows 上安装器写入 `C:\Program Files\Git LFS`，该目录会被加入持久化 `PATH`；
  若 `git lfs` 仍找不到，开新 shell。
- **`ssh` 抱怨 `ControlPath` socket** —— 过期的复用 socket 可以安全删除：
  `rm -f ~/.ssh/control-*`。复用只在 Unix 启用；Windows OpenSSH 不支持。
- **tmux over ssh 报 `missing or unsuitable terminal: xterm-ghostty`**（同时
  Delete 或方向键失效）—— 远程缺少 Ghostty 的 terminfo 条目，`ssh-terminfo` 在没有
  `tic` 时无法安装。按上文“远程主机与 `xterm-ghostty` terminfo”的 SOP 处理。
- **`bat` 警告 `Pager 'less' not found, outputting to stdout instead`** ——
  Windows 不提供 `less`，Git for Windows 安装器只把 `Git\cmd` 加入 `PATH`。profile
  会把 Git 的 `usr\bin` 加入 `PATH` 并设置 `PAGER=less`；重新 `chezmoi apply` 并开
  新 shell，然后检查 `Get-Command less`。单次不分页输出可用
  `bat --paging=never`。
- **`bat` 报 Catppuccin 主题未知** —— bat 0.26+ 内置该主题，Homebrew 和 winget
  构建足够新。Ubuntu 26.04 仍打包 0.25.0，因此主题托管在
  `~/.config/bat/themes/` 并由 `run_onchange_after_55-bat-theme.sh.tmpl` 编译进
  cache；删除 `~/.cache/bat` 后运行 `bat cache --build`。如果 `PATH` 上更旧的二进制
  优先，升级它或删除 `~/.config/bat/config` 中的 `--theme` 行。
- **VS Code 显示默认主题** —— 扩展安装是 best-effort，只在 `code` 可用时运行。
  开新 shell 并运行 `code --install-extension Catppuccin.catppuccin-vsc`；托管设置
  已选择 “Catppuccin Mocha”。
- **某个 Catppuccin 主题缺失（btop、eza、Neovim、tmux、OpenCode、VS Code 或
  yazi）** —— 运行 `chezmoi apply`。eza 读取 `EZA_CONFIG_DIR`，OpenCode 读取
  `~/.config/opencode/cli.json`（不是 `opencode.json`），yazi 读取
  `YAZI_CONFIG_HOME`（PowerShell profile 设置）或 Unix 上的 `~/.config/yazi`，
  tmux 需要 `run_onchange_after_56-tmux-catppuccin.sh.tmpl` 克隆的插件（git 加
  网络）。Neovim 0.12+ 首次启动用 `vim.pack` 安装 `catppuccin/nvim`，也需要 git
  加网络；克隆失败会警告并保留默认配色。Neovim 0.11（Ubuntu 26.04）没有
  `vim.pack`，按设计保留默认配色。btop 修改设置时会重写 `btop.conf`，因此
  `chezmoi apply` 会还原托管主题和默认值。
- **`gh`、`lazygit` 或 `rg` 忽略托管配置** —— 它们读取 `GH_CONFIG_DIR`、
  `LG_CONFIG_FILE` 和 `RIPGREP_CONFIG_PATH`，fish 和 PowerShell profile 会导出。
  apply 后开新 shell，并检查 `echo $env:GH_CONFIG_DIR`（PowerShell）或
  `echo $GH_CONFIG_DIR`（fish）。
- **某条命令解析到 `/mnt/c/...`** —— WSL 会追加 Windows `PATH`，因此没有原生二进制
  时 `prettier`、`zellij`、`emacs` 等可能落到 Windows shim。安装脚本在探测时忽略
  `/mnt` 和 `*.exe`，所以重新 `chezmoi apply` 安装原生包，而不是调用 Windows 可执行
  文件。
- **OpenCode 在 WSL 报 `Managed service port ... already in use`** —— 镜像网络会
  为 guest 临时端口在 Windows 主机保留 4096 个端口，因此固定端口可能无法绑定，即使
  `netstat`/`ss` 看不到占用。全新安装由
  `run_onchange_after_60-opencode-port.sh.tmpl` 固定为 48800；已有安装仍失败时运行
  `opencode service set port 48800`。如果保留块移动了，
  `cat /proc/sys/net/ipv4/ip_local_port_range` 显示当前位置。
- **apt 仍从 archive.ubuntu.com 下载** —— 05 脚本只在 Ubuntu 运行。检查
  `/etc/os-release`（`ID=ubuntu`）并运行 `chezmoi apply`。原源文件保留为 `*.orig`。
- **WezTerm 打开 PowerShell 或找不到 WSL 发行版** ——
  `dot_config/wezterm/wezterm.lua` 中的发行版名称必须匹配
  `wsl --list --quiet`；更新 `distribution` 并重新加载配置。
- **Windows Terminal 仍显示旧设置或重复 Ubuntu profile** —— `chezmoi apply` 后
  重启 Windows Terminal。如果发行版不叫 `Ubuntu`，更新
  `AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`
  中的 `Ubuntu` profile commandline。
- **WSL/Ubuntu 没有安装** —— 首次 `wsl --install` 需要提权 PowerShell，可能还要
  重启。运行 `wsl --install --no-distribution`，按提示重启，再重新
  `chezmoi apply`（删除 `40-wsl.ps1` 的 `entryState` 键强制运行）。
- **无法通过 SSH 访问 Windows 主机** —— OpenSSH Server 可选功能和 `sshd` 配置需要
  提权 apply。检查 `Get-Service sshd`、
  `Get-WindowsCapability -Online -Name OpenSSH.Server*` 和
  `Get-NetFirewallRule -DisplayName 'Windows SSH (TCP 22)'`。如果服务因 WSL 占用
  22 端口而启动失败，运行 `wsl --shutdown` 并重启服务。连接后
  `$PSVersionTable.PSVersion` 应报告 7.x；若报告 5.1，检查
  `Get-ItemProperty HKLM:\SOFTWARE\OpenSSH` 的 `DefaultShell` 值。
- **其他机器无法访问 WSL2 的 SSH 或 mosh** —— 检查 `~/.wslconfig` 是否包含
  `networkingMode=mirrored`，运行 `wsl --shutdown`，重新打开 Ubuntu。确认规则存在
  （`Get-NetFirewallRule -DisplayName 'WSL2 *'` 和
  `Get-NetFirewallHyperVRule -Name 'WSL2-*'`）。如果之前的非提权 apply 跳过了它们，
  删除 `40-wsl.ps1` 的 `entryState` 键（见上文）并从提权 shell 重新 apply。Ubuntu
  内 `sudo sshd -T | grep -i '^port'` 应报告 2222，
  `sudo ss -lntp | grep 2222` 应显示监听，`systemctl status ssh.socket` 应为
  active。客户端和 Windows 之间的网络防火墙不能阻断 mosh UDP 60000-61000。
- **WSL apt 报告 `openssh-server` 半配置** —— 镜像网络意味着 Windows OpenSSH
  占用 22，`openssh-server` 的 postinst 无法在那里启动 `ssh.socket`，会让 dpkg 处于
  半配置状态；之后每次 apt 事务都会失败。包脚本会检测并用临时 `policy-rc.d`
  （退出 101）运行 apt，在安装前用 `dpkg --configure -a` 修复 dpkg，因此
  `chezmoi update && chezmoi apply` 会收敛。手动修复：用
  `sudo sh -c 'printf "#!/bin/sh\nexit 101\n" > /usr/sbin/policy-rc.d'` 和
  `sudo chmod 755 /usr/sbin/policy-rc.d` 安装同样的守卫，运行
  `sudo dpkg --configure -a`，然后删除 `/usr/sbin/policy-rc.d` 并重新 apply。
  SSH socket 在重启后生效。
- **WSL sshd 报 `Address already in use`** —— 另一个 WSL 发行版、残留的 `sshd` 或
  手动改端口的 Windows sshd 已占用 2222。在 PowerShell 中用
  `Get-NetTCPConnection -LocalPort 2222 -State Listen` 检查，然后移动另一个监听者或
  在 `run_onchange_after_45-wsl-ssh.sh.tmpl` 和防火墙规则中修改 WSL 端口。
- **Spacemacs 没有克隆** —— 检查 `chezmoi apply` 输出。已存在但不是 git checkout
  的 `~/.emacs.d` 会被刻意保留；克隆需要 git 和网络。已有 checkout 在其他分支时只
  警告而不自动切换；运行 `git -C ~/.emacs.d checkout develop` 切换。修复后删除脚本
  的 `entryState` 键重试。
- **Windows 上 Emacs 忽略 `~/.emacs.d`** —— 未设置 `HOME` 时 Emacs 使用
  `%APPDATA%\Roaming`。Spacemacs 脚本在缺失时设置用户级 `HOME`；开新 shell 或注销
  让 GUI Emacs 看到它。
