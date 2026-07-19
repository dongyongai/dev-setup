# dev-setup

用于在 macOS、Windows 与 Ubuntu 上安装或更新个人开发环境的确定性脚本和 Codex Skill。

Windows 采用 **Windows Host + WSL Ubuntu**：PowerShell 配置 Windows Terminal 与 WSL，WSL 内部复用 Ubuntu 脚本。因此 Ubuntu 脚本既适用于云服务器和原生 Ubuntu，也适用于 Windows 开发环境。

## 支持的平台

| 平台 | 执行层 | 推荐 Terminal Emulator |
| --- | --- | --- |
| Ubuntu | Bash | 本地终端；通过 SSH 使用时由客户端选择 |
| Windows | PowerShell + WSL Ubuntu | Windows Terminal |
| macOS | Bash + Homebrew | Ghostty 或 Muxy |

## 安装结果与功能

| 组件 | Ubuntu | Windows + WSL | macOS | 主要功能 |
| --- | --- | --- | --- | --- |
| Docker | Docker Engine | WSL 内的 Docker Engine | Colima + Docker CLI + Docker Compose | 容器构建、运行与 Compose 编排 |
| Go | 最新 stable | 安装在 WSL Ubuntu | Homebrew stable | Go 开发与构建 |
| Python | 最新 stable | 安装在 WSL Ubuntu | Homebrew stable | Python 运行时与开发工具 |
| Node.js | 最新 stable | 安装在 WSL Ubuntu | Homebrew stable | Node.js 与 npm 开发环境 |
| Zsh | 可选，默认跳过 | 可选，复用 Ubuntu 脚本 | 可选，默认跳过 | 交互 Shell、History 与 Completion |
| Starship | 可选 | 可选 | 可选 | `Catppuccin Powerline` Prompt，使用 preset 默认 palette，并隐藏当前时间 |
| Autosuggestions / Syntax Highlighting | 可选 | 可选 | 可选 | 历史命令建议与实时语法高亮 |
| Yazi | 可选 | 可选 | 可选 | Terminal File Manager，使用默认配置 |
| Fastfetch | 可选 | 可选 | 可选 | 系统信息展示；使用 decksters-lab theme |
| fzf / zoxide | 可选 | 可选 | 可选 | 模糊搜索与智能目录跳转 |
| The Fuck | 可选 | 可选 | 可选 | 命令输入错误后的交互纠正 |
| Maple Mono NF | 手动配置客户端 | 手动安装并配置 Windows Terminal | CLI 步骤通过 Homebrew Cask 安装 | Powerline 与 Nerd Font 图标显示 |

> CLI Environment 会修改 Zsh 与用户配置，因此所有平台均默认不选择，只有用户明确确认后才执行。

## 快速开始

### Ubuntu 或 WSL Ubuntu

```bash
chmod +x install.sh platforms/ubuntu/*.sh platforms/ubuntu/scripts/*.sh
./install.sh
```

### macOS

推荐先安装 Ghostty 或 Muxy，再运行：

```bash
chmod +x install.sh platforms/macos/*.sh platforms/macos/scripts/*.sh
./install.sh
```

### Windows

推荐使用 Windows Terminal。脚本会通过 WinGet 安装或更新它：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\platforms\windows\install-or-update-all.ps1
```

## 安全与交互原则

- 使用普通用户运行 Bash scripts；系统级操作通过 `sudo` 提权。
- 密码必须由用户手动输入，脚本不读取或保存 credentials。
- 修改 Zsh、`.zshrc`、Starship、Yazi 或 Fastfetch 默认不选择。
- 生成 Starship `Catppuccin Powerline` 配置前会备份已有 `starship.toml`。
- macOS 使用 Colima 管理 Docker runtime，不安装 Docker Desktop 或 OrbStack。
- 覆盖配置前创建 backup。
- Windows 字体和 Terminal Profile 等 GUI 设置通过注释给出手动指引。

## 目录

```text
platforms/ubuntu/   Ubuntu 与 WSL 内部脚本
platforms/windows/  Windows Host PowerShell 脚本
platforms/macos/    macOS Homebrew 脚本
skills/             setup-dev-environment Codex Skill
docs/               面向用户的平台说明
```

## Codex Skill

Skill 位于：

```text
skills/setup-dev-environment
```

安装到 Codex 后可以这样调用：

```text
使用 $setup-dev-environment 检查并配置这台开发电脑。
```

Skill 负责识别平台、解释计划、征得授权和调用确定性脚本；Bash/PowerShell scripts 仍是真正的执行层。
