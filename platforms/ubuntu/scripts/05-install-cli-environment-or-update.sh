#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 运行环境检查：脚本面向 Ubuntu，必须由拥有 sudo 权限的普通用户运行。
# ============================================================
if [ "${EUID}" -eq 0 ]; then
  echo "错误：请使用普通用户运行此脚本，不要直接使用 root。" >&2
  exit 1
fi

if [ ! -r /etc/os-release ]; then
  echo "错误：无法识别当前操作系统。" >&2
  exit 1
fi

. /etc/os-release
if [ "${ID:-}" != "ubuntu" ]; then
  echo "错误：此脚本仅支持 Ubuntu，当前系统为 ${PRETTY_NAME:-unknown}。" >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "错误：系统未安装 sudo，请先让管理员安装并授权当前用户。" >&2
  exit 1
fi

case "$(dpkg --print-architecture)" in
  amd64)
    DEB_ARCH="amd64"
    RUST_TARGET="x86_64-unknown-linux-gnu"
    ;;
  arm64)
    DEB_ARCH="arm64"
    RUST_TARGET="aarch64-unknown-linux-gnu"
    ;;
  *)
    echo "错误：目前仅支持 Ubuntu amd64 和 arm64。" >&2
    exit 1
    ;;
esac

# ============================================================
# 通用变量与辅助函数：所有用户级命令统一安装到 ~/.local/bin。
# ============================================================
LOCAL_BIN="$HOME/.local/bin"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config-backups/dev-setup/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$LOCAL_BIN" "$CONFIG_HOME" "$BACKUP_DIR"
export PATH="$LOCAL_BIN:$PATH"

backup_path() {
  local path="$1"
  if [ -e "$path" ] || [ -L "$path" ]; then
    cp -a "$path" "$BACKUP_DIR/"
  fi
}

github_asset_url() {
  local repository="$1"
  local name_regex="$2"

  curl -fsSL "https://api.github.com/repos/$repository/releases/latest" |
    jq -r --arg regex "$name_regex" \
      '.assets[] | select(.name | test($regex)) | .browser_download_url' |
    head -n 1
}

# ============================================================
# APT 基础工具：使用 apt 安装 Shell、插件和现代命令行工具。
# ============================================================
echo "正在准备 APT packages，需要 sudo 权限。"
sudo -v
sudo apt update
sudo apt install -y \
  ca-certificates \
  curl \
  file \
  fzf \
  git \
  imagemagick \
  jq \
  p7zip-full \
  unzip \
  xz-utils \
  zoxide \
  zsh \
  zsh-autosuggestions \
  zsh-syntax-highlighting

# Yazi 的部分预览能力依赖 ffmpeg；精简服务器找不到时不阻断安装。
if apt-cache show ffmpeg >/dev/null 2>&1; then
  sudo apt install -y ffmpeg
fi

# ============================================================
# Starship：使用官方安装脚本安装或更新最新版 Prompt。
# ============================================================
echo "正在安装或更新 Starship..."
curl -fsSL https://starship.rs/install.sh |
  sh -s -- --yes --bin-dir "$LOCAL_BIN"

# 使用 Catppuccin Powerline preset，并保留 preset 自带的默认 palette。
# 已有 starship.toml 会先备份，方便用户恢复自己的配置。
echo "正在应用 Starship Catppuccin Powerline preset（默认 palette）..."
backup_path "$CONFIG_HOME/starship.toml"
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

# ============================================================
# Yazi：从 GitHub Release 安装或覆盖更新 yazi 与 ya。
# ============================================================
echo "正在安装或更新 Yazi..."
YAZI_URL="$(github_asset_url 'sxyazi/yazi' "yazi-${RUST_TARGET}\\.zip$")"
if [ -z "$YAZI_URL" ] || [ "$YAZI_URL" = "null" ]; then
  echo "错误：无法找到适用于 $RUST_TARGET 的 Yazi Release。" >&2
  exit 1
fi

YAZI_TEMP="$(mktemp -d)"
trap 'rm -rf "$YAZI_TEMP"' EXIT
curl -fL --retry 3 "$YAZI_URL" -o "$YAZI_TEMP/yazi.zip"
unzip -q "$YAZI_TEMP/yazi.zip" -d "$YAZI_TEMP/unpacked"
install -m 0755 "$(find "$YAZI_TEMP/unpacked" -type f -name yazi | head -n 1)" "$LOCAL_BIN/yazi"
install -m 0755 "$(find "$YAZI_TEMP/unpacked" -type f -name ya | head -n 1)" "$LOCAL_BIN/ya"

# ============================================================
# Fastfetch：安装最新官方 DEB，并应用 decksters-lab/fastfetch 主题。
# ============================================================
echo "正在安装或更新 Fastfetch..."
FASTFETCH_URL="$(github_asset_url 'fastfetch-cli/fastfetch' "fastfetch-linux-${DEB_ARCH}\\.deb$")"
if [ -z "$FASTFETCH_URL" ] || [ "$FASTFETCH_URL" = "null" ]; then
  echo "错误：无法找到适用于 $DEB_ARCH 的 Fastfetch DEB。" >&2
  exit 1
fi

curl -fL --retry 3 "$FASTFETCH_URL" -o "$YAZI_TEMP/fastfetch.deb"
sudo dpkg -i "$YAZI_TEMP/fastfetch.deb"

echo "正在应用 decksters-lab/fastfetch theme..."
git clone --depth 1 https://github.com/decksters-lab/fastfetch.git \
  "$YAZI_TEMP/decksters-fastfetch"
backup_path "$CONFIG_HOME/fastfetch"
rm -rf "$CONFIG_HOME/fastfetch"
cp -a "$YAZI_TEMP/decksters-fastfetch/fastfetch" "$CONFIG_HOME/fastfetch"

# 使用用户指定的 Sixel 尺寸。图片能否显示取决于本地 Terminal Emulator。
sed -i '/"logo"[[:space:]]*:/a\    "type": "sixel",' \
  "$CONFIG_HOME/fastfetch/config.jsonc"
sed -i '/"source"[[:space:]]*:/a\    "width": 50,' \
  "$CONFIG_HOME/fastfetch/config.jsonc"
sed -i 's/"height"[[:space:]]*:[[:space:]]*[0-9]\+/"height": 21/' \
  "$CONFIG_HOME/fastfetch/config.jsonc"

# 手动操作指引：
# 1. Sixel 是客户端 Terminal Emulator 的能力，不是 Ubuntu server 的系统能力。
# 2. Windows Terminal 需要使用支持 Sixel 的新版本；SSH 时也由本地终端决定。
# 3. 若只能看到 Ubuntu Logo，可将 type 改成 "chafa"，或删除整个 logo.type 配置。
# 4. decksters-lab theme 使用 Nerd Font 图标，客户端推荐 Maple Mono NF。

# ============================================================
# The Fuck：安装在独立 Python 3.11 环境，避免影响项目 Python。
# ============================================================
echo "正在安装或更新 uv 与 The Fuck..."
if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$LOCAL_BIN:$PATH"
fi

# The Fuck 3.32 依赖 Python 3.11 中仍存在的 distutils，不使用 Python 3.12+。
uv tool install --force --python 3.11 thefuck

# ============================================================
# Zsh：写入可重复更新的托管配置块，不覆盖用户在块外的自定义内容。
# ============================================================
echo "正在配置 Zsh completion、Autosuggestions、Highlighting 与现代工具..."
backup_path "$HOME/.zshrc"
touch "$HOME/.zshrc"

ZSH_BLOCK="$(mktemp)"
cat >"$ZSH_BLOCK" <<'EOF'
# >>> ubuntu-dev-setup CLI >>>
# 用户级命令目录
export PATH="$HOME/.local/bin:$PATH"

# History 配置
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# Zsh completion：启用菜单和大小写不敏感匹配
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# 根据当前输入前缀使用上下方向键搜索 History
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# fzf Completion 与 Key Bindings
[[ -r /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# zoxide 智能目录跳转
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Yazi 快捷命令
alias y='yazi'

# Fish-like Autosuggestions
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# The Fuck 命令纠错
command -v thefuck >/dev/null 2>&1 && eval "$(thefuck --alias)"

# Starship Prompt
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# Syntax Highlighting 必须尽量放在自定义 Widget 之后
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# <<< ubuntu-dev-setup CLI <<<
EOF

ZSH_WITHOUT_OLD_BLOCK="$(mktemp)"
awk '
  /^# >>> ubuntu-dev-setup CLI >>>$/ { skipping=1; next }
  /^# <<< ubuntu-dev-setup CLI <<<$/ { skipping=0; next }
  !skipping { print }
' "$HOME/.zshrc" >"$ZSH_WITHOUT_OLD_BLOCK"

cat "$ZSH_WITHOUT_OLD_BLOCK" "$ZSH_BLOCK" >"$HOME/.zshrc"
rm -f "$ZSH_BLOCK" "$ZSH_WITHOUT_OLD_BLOCK"

# ============================================================
# 默认 Shell：尝试切换到 Zsh；失败时打印手动操作指引。
# ============================================================
ZSH_PATH="$(command -v zsh)"
CURRENT_LOGIN_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
if [ "$CURRENT_LOGIN_SHELL" != "$ZSH_PATH" ]; then
  echo "正在把默认 Shell 切换为 Zsh，可能需要输入当前用户密码。"
  if ! chsh -s "$ZSH_PATH"; then
    echo "自动执行 chsh 失败，请手动运行：chsh -s $ZSH_PATH" >&2
  fi
fi

# 手动操作指引：Font 必须安装在访问服务器的本地电脑上。
# Windows Terminal：先在 Windows 安装 Maple Mono NF，再进入 Settings > Ubuntu/SSH Profile > Appearance > Font face。
# macOS/Linux Terminal：同样在客户端安装 Maple Mono NF，并在所用 Terminal Profile 中选择它。
# 服务器本身不需要安装 Nerd Font；SSH 不会把服务器字体传输到本地终端。

# ============================================================
# 最终验证与中文汇总。
# ============================================================
echo
echo "正在验证命令行环境..."
zsh --version
starship --version | head -n 1
yazi --version | head -n 1
fastfetch --version
thefuck --version
fzf --version
zoxide --version

echo
echo "============================================================"
echo "Ubuntu CLI environment install or update 已完成。"
echo "配置备份目录：$BACKUP_DIR"
echo "请重新登录，或立即运行：exec zsh"
echo "Fastfetch：fastfetch"
echo "Yazi：yazi（或快捷命令 y）"
echo "The Fuck：输错命令后运行 fuck"
echo "注意：Maple Mono NF 与 Sixel 支持需要在客户端 Terminal Emulator 中手动配置。"
if grep -qi microsoft /proc/version 2>/dev/null; then
  echo "Windows / WSL 推荐 Terminal Emulator：Windows Terminal。"
fi
echo "============================================================"
