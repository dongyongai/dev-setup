Windows 平台采用 Windows Host + WSL Ubuntu 架构：

1. 在 PowerShell 中运行 install-or-update-all.ps1。
2. PowerShell 脚本安装或更新 Windows Terminal，并按选择安装 WSL Ubuntu。
3. Ubuntu 内部复用 platforms/ubuntu 的 Bash 脚本。
4. Maple Mono NF 与 Windows Terminal Font face 需要用户在 Windows 侧手动设置。
5. Windows 原生环境不重复安装 Go、Python、Node.js 和 Docker Engine。
