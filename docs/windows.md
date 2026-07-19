# Windows 与 WSL 环境

Windows 平台采用两层结构：

```text
Windows Host
├── Windows Terminal
└── WSL Ubuntu
    ├── Docker Engine
    ├── Go / Python / Node.js
    └── Zsh / Starship / Yazi
```

在 PowerShell 中运行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\platforms\windows\install-or-update-all.ps1
```

PowerShell 脚本负责 Windows Terminal、WSL 和 Ubuntu distribution；随后可以调用 Ubuntu Bash 脚本配置 WSL 内部环境。

推荐使用 **Windows Terminal** 作为 Terminal Emulator，Windows 脚本会通过 WinGet 安装或更新它。Maple Mono NF 必须安装在 Windows Host，并在 Windows Terminal 的 Ubuntu Profile 中选择。建议把源代码保存在 WSL 的 `~/workspace`，避免 Node.js、Git 权限和文件系统性能问题。

选择安装 CLI Environment 后，WSL 内的 Starship 会应用 `Catppuccin Powerline` preset 及其默认 palette，并隐藏当前时间。
