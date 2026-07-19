#!/usr/bin/env bash
set -euo pipefail

# macOS CLI environment：安装工具并配置必要的 Zsh initialization。
if ! command -v brew >/dev/null 2>&1; then
  echo "错误：请先安装 Homebrew。" >&2
  exit 1
fi

BACKUP_DIR="$HOME/.config-backups/dev-setup/$(date +%Y%m%d-%H%M%S)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
mkdir -p "$BACKUP_DIR" "$CONFIG_HOME"

brew install starship yazi fzf zoxide fastfetch uv zsh-autosuggestions zsh-syntax-highlighting
if ! brew list --cask font-maple-mono-nf >/dev/null 2>&1; then
  brew install --cask font-maple-mono-nf
elif brew outdated --cask font-maple-mono-nf | grep -qx font-maple-mono-nf; then
  brew upgrade --cask font-maple-mono-nf
else
  echo "Maple Mono NF 已是最新版本。"
fi

# The Fuck 使用隔离的 Python 3.11，避免与项目 Python 冲突。
uv tool install --force --python 3.11 thefuck

# Starship 使用 Catppuccin Powerline preset，并保留 preset 自带的默认 palette。
if [ -e "$CONFIG_HOME/starship.toml" ]; then
  cp -a "$CONFIG_HOME/starship.toml" "$BACKUP_DIR/starship.toml"
fi
echo "正在应用 Starship Catppuccin Powerline preset（默认 palette）..."
starship preset catppuccin-powerline -o "$CONFIG_HOME/starship.toml"


# 保留 Catppuccin Powerline 的默认 palette，但按用户偏好隐藏当前时间。
STARSHIP_TEMP="$(mktemp)"
awk '''
  /^\[time\]$/ { in_time=1; print; next }
  /^\[/ { in_time=0 }
  in_time && /^disabled = false$/ { print "disabled = true"; next }
  { print }
''' "$CONFIG_HOME/starship.toml" >"$STARSHIP_TEMP"
mv "$STARSHIP_TEMP" "$CONFIG_HOME/starship.toml"

# Yazi 使用默认配置，不创建或覆盖 yazi.toml。

touch "$HOME/.zshrc"
cp "$HOME/.zshrc" "$BACKUP_DIR/zshrc"

managed_block="$(mktemp)"
cat >"$managed_block" <<'EOF'
# >>> dev-setup macOS CLI >>>
eval "$(brew shellenv)"

HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

bindkey -e
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
alias y='yazi'
command -v thefuck >/dev/null 2>&1 && eval "$(thefuck --alias)"
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

[[ -r "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -r "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
# <<< dev-setup macOS CLI <<<
EOF

without_old="$(mktemp)"
awk '
  /^# >>> dev-setup macOS CLI >>>$/ { skip=1; next }
  /^# <<< dev-setup macOS CLI <<<$/ { skip=0; next }
  !skip { print }
' "$HOME/.zshrc" >"$without_old"
cat "$without_old" "$managed_block" >"$HOME/.zshrc"
rm -f "$without_old" "$managed_block"

echo "CLI Environment 已完成；配置备份：$BACKUP_DIR"
echo "请在所用 Terminal Profile 中手动选择 Maple Mono NF，然后运行 exec zsh。"
echo "macOS 推荐 Terminal Emulator：Ghostty 或 Muxy，请根据偏好从官方渠道安装。"
