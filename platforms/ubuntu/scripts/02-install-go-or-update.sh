#!/usr/bin/env bash
set -euo pipefail

# 用户级安装目录；安装和更新都不会使用 sudo。
INSTALL_ROOT="$HOME/.local"
BIN_DIR="$INSTALL_ROOT/bin"

# 将 Ubuntu/Debian 架构名称转换为 Go 官方下载架构名称。
case "$(dpkg --print-architecture 2>/dev/null || uname -m)" in
  amd64|x86_64) GO_ARCH="amd64" ;;
  arm64|aarch64) GO_ARCH="arm64" ;;
  *) echo "错误：当前 CPU 架构不受此脚本支持。" >&2; exit 1 ;;
esac

# 创建临时目录，脚本退出时自动清理下载和元数据文件。
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

# 从 Go 官方 API 查询最新正式版；go.dev 不可用时使用官方中国镜像。
echo "正在查询 Go 最新正式版..."
if ! curl -fsSL --retry 3 -o "$TEMP_DIR/releases.json" 'https://go.dev/dl/?mode=json'; then
  curl -fsSL --retry 3 -o "$TEMP_DIR/releases.json" 'https://golang.google.cn/dl/?mode=json'
fi
GO_TAG="$(sed -n '/"version"/ { s/.*"version": "\(go[0-9.]*\)".*/\1/p; q; }' "$TEMP_DIR/releases.json")"
GO_VERSION="${GO_TAG#go}"
GO_ARCHIVE="${GO_TAG}.linux-${GO_ARCH}.tar.gz"
GO_SHA256="$(awk -v file="$GO_ARCHIVE" '
  index($0, "\"filename\": \"" file "\"") { found=1 }
  found && /"sha256"/ { gsub(/[",]/, "", $2); print $2; exit }
' "$TEMP_DIR/releases.json")"
if [ -z "$GO_VERSION" ] || [ -z "$GO_SHA256" ]; then
  echo "错误：无法从 Go 官方 API 解析最新版本或 SHA-256。" >&2
  exit 1
fi

# 检测当前可用的 Go 版本，并判断是否需要安装或更新。
CURRENT_VERSION=""
if command -v go >/dev/null 2>&1; then
  CURRENT_VERSION="$(go version | sed -n 's/.* go\([0-9.]*\) .*/\1/p')"
fi
if [ -n "$CURRENT_VERSION" ] && [ "$(printf '%s\n%s\n' "$GO_VERSION" "$CURRENT_VERSION" | sort -V | tail -n 1)" = "$CURRENT_VERSION" ]; then
  echo "当前 Go 版本为 ${CURRENT_VERSION}，最新正式版为 ${GO_VERSION}，无需更新。"
  exit 0
fi
if [ -n "$CURRENT_VERSION" ]; then
  echo "检测到 Go ${CURRENT_VERSION}，将更新至 ${GO_VERSION}。"
else
  echo "未检测到 Go，将安装 ${GO_VERSION}。"
fi

# 下载与当前 CPU 架构匹配的 Go 官方 Linux 安装包。
echo "正在下载 Go ${GO_VERSION}..."
curl -fL --retry 3 -o "$TEMP_DIR/$GO_ARCHIVE" "https://dl.google.com/go/$GO_ARCHIVE"

# 使用官方 API 返回的 SHA-256 校验安装包完整性。
echo "正在校验 Go 安装包..."
printf '%s  %s\n' "$GO_SHA256" "$TEMP_DIR/$GO_ARCHIVE" | sha256sum -c -

# 覆盖当前用户以前的 Go 安装，并刷新命令软链接。
echo "正在安装 Go 到 $INSTALL_ROOT/go..."
mkdir -p "$BIN_DIR"
rm -rf "$INSTALL_ROOT/go"
tar -C "$INSTALL_ROOT" -xzf "$TEMP_DIR/$GO_ARCHIVE"
ln -sfn "$INSTALL_ROOT/go/bin/go" "$BIN_DIR/go"
ln -sfn "$INSTALL_ROOT/go/bin/gofmt" "$BIN_DIR/gofmt"

# 确保新登录 shell 可以从 PATH 中找到用户级命令。
if ! grep -Fq '$HOME/.local/bin' "$HOME/.profile" 2>/dev/null; then
  printf '\n# 用户级开发工具\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.profile"
fi

# 验证新安装的 Go 版本和目标平台。
echo "正在验证 Go 安装..."
"$BIN_DIR/go" version
"$BIN_DIR/go" env GOROOT GOOS GOARCH

# 打印安装或更新结果。
echo
echo "Go ${GO_VERSION} install or update 完成。"
echo "安装目录：$INSTALL_ROOT/go"
echo "请重新登录 shell 或执行 source ~/.profile，然后运行：go version"