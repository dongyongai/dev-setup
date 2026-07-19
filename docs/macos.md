# macOS 环境

macOS 使用 Homebrew 管理 stable Go、Python、Node.js、Starship、Yazi 和其他 CLI tools：

```bash
./platforms/macos/install-or-update-all.sh
```

Docker runtime 使用 Colima，并同时安装 Docker CLI 与 Docker Compose。Zsh 与相关配置默认跳过。

脚本可以通过 Homebrew Cask 安装 Maple Mono NF，但仍需在所用 Terminal Profile 中手动选择字体。Terminal Emulator 推荐 **Ghostty** 或 **Muxy**，请根据个人偏好从官方渠道安装。

Starship 使用 `Catppuccin Powerline` preset 及其默认 palette，并隐藏当前时间；生成配置前会备份已有的 `~/.config/starship.toml`。Yazi 使用默认配置。
