# Ubuntu 环境

Ubuntu 流程同时支持：

- 原生 Ubuntu server；
- Ubuntu desktop；
- Windows 上的 WSL Ubuntu。

由拥有 `sudo` 权限的普通用户运行：

```bash
./platforms/ubuntu/install-or-update-all.sh
```

默认处理 Docker Engine、Go、Python 和 Node.js。Zsh、Starship、Yazi、Fastfetch 与 The Fuck 属于可选 CLI Environment，默认不修改，只有明确输入 `y` 或 `yes` 才执行。

WSL 与原生 Ubuntu 使用相同安装脚本；差异仅在宿主能力：Windows Terminal 字体、Sixel 和 WSL 安装由 Windows 侧负责。

Starship 使用 `Catppuccin Powerline` preset 及其默认 palette，并隐藏当前时间；生成配置前会备份已有的 `~/.config/starship.toml`。Yazi 使用默认配置。

在 Windows 的 WSL Ubuntu 中使用时，推荐安装 **Windows Terminal**，并在 Ubuntu Profile 中选择 Maple Mono NF。原生 Ubuntu server 通过 SSH 使用时，字体和 Terminal Emulator 应安装在客户端电脑上。
