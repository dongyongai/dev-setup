#!/usr/bin/env bash
set -euo pipefail

# 用户级安装目录；Node.js 安装和更新都不会使用 sudo。
INSTALL_ROOT="$HOME/.local"
BIN_DIR="$INSTALL_ROOT/bin"

# 将 Ubuntu 架构名称转换为 Node.js 下载架构和 libatomic multiarch 目录。
case "$(dpkg --print-architecture)" in
  amd64) NODE_ARCH="x64"; DEB_MULTIARCH="x86_64-linux-gnu" ;;
  arm64) NODE_ARCH="arm64"; DEB_MULTIARCH="aarch64-linux-gnu" ;;
  *) echo "错误：当前 CPU 架构不受此脚本支持。" >&2; exit 1 ;;
esac
LIBATOMIC_DIR="$INSTALL_ROOT/libatomic/usr/lib/$DEB_MULTIARCH"

# 创建临时目录，脚本退出时自动清理下载和元数据文件。
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

# 从 Node.js 官方 release index 查询最新 Current 正式版。
echo "正在查询 Node.js 最新正式版..."
curl -fsSL --retry 3 -o "$TEMP_DIR/index.json" https://nodejs.org/dist/index.json
NODE_TAG="$(sed -n '/"version"/ { s/.*"version":"\(v[0-9.]*\)".*/\1/p; q; }' "$TEMP_DIR/index.json")"
NODE_VERSION="${NODE_TAG#v}"
if [ -z "$NODE_VERSION" ]; then
  echo "错误：无法从 Node.js 官方 release index 解析最新正式版。" >&2
  exit 1
fi
NODE_DIR_NAME="node-v${NODE_VERSION}-linux-${NODE_ARCH}"
NODE_ARCHIVE="${NODE_DIR_NAME}.tar.xz"

# 检测当前可用的 Node.js 版本，并判断是否需要安装或更新。
CURRENT_VERSION=""
if command -v node >/dev/null 2>&1; then
  CURRENT_VERSION="$(node --version | sed 's/^v//')"
fi
if [ -n "$CURRENT_VERSION" ] && [ "$(printf '%s\n%s\n' "$NODE_VERSION" "$CURRENT_VERSION" | sort -V | tail -n 1)" = "$CURRENT_VERSION" ]; then
  echo "当前 Node.js 版本为 ${CURRENT_VERSION}，最新正式版为 ${NODE_VERSION}，无需更新。"
  exit 0
fi
if [ -n "$CURRENT_VERSION" ]; then
  echo "检测到 Node.js ${CURRENT_VERSION}，将更新至 ${NODE_VERSION}。"
else
  echo "未检测到 Node.js，将安装 ${NODE_VERSION}。"
fi

# 下载与当前 CPU 架构匹配的 Node.js 安装包和 SHA-256 清单。
echo "正在下载 Node.js v${NODE_VERSION}..."
curl -fL --retry 3 -o "$TEMP_DIR/$NODE_ARCHIVE" "https://nodejs.org/dist/v${NODE_VERSION}/$NODE_ARCHIVE"
curl -fL --retry 3 -o "$TEMP_DIR/SHASUMS256.txt" "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt"

# 使用 Node.js 官方 SHA-256 清单校验安装包。
echo "正在校验 Node.js 安装包..."
(
  cd "$TEMP_DIR"
  grep "  $NODE_ARCHIVE\$" SHASUMS256.txt | sha256sum -c -
)

# 覆盖当前用户以前的 Node.js 安装，并刷新命令软链接。
echo "正在安装 Node.js 到 $INSTALL_ROOT/node..."
mkdir -p "$BIN_DIR"
rm -rf "$INSTALL_ROOT/node-v"*-linux-* "$INSTALL_ROOT/node"
tar -C "$INSTALL_ROOT" -xJf "$TEMP_DIR/$NODE_ARCHIVE"
ln -s "$INSTALL_ROOT/$NODE_DIR_NAME" "$INSTALL_ROOT/node"
ln -sfn "$INSTALL_ROOT/node/bin/node" "$BIN_DIR/node"
ln -sfn "$INSTALL_ROOT/node/bin/npm" "$BIN_DIR/npm"
ln -sfn "$INSTALL_ROOT/node/bin/npx" "$BIN_DIR/npx"

# Node.js 缺少 libatomic.so.1 时，从当前 Ubuntu 软件源下载并解压用户级运行库。
if ! LD_LIBRARY_PATH="$LIBATOMIC_DIR:${LD_LIBRARY_PATH:-}" "$BIN_DIR/node" --version >/dev/null 2>&1; then
  echo "正在安装 Node.js 所需的 libatomic 用户级运行库..."
  (
    cd "$TEMP_DIR"
    apt download libatomic1
    rm -rf "$INSTALL_ROOT/libatomic"
    mkdir -p "$INSTALL_ROOT/libatomic"
    dpkg-deb -x libatomic1_*.deb "$INSTALL_ROOT/libatomic"
  )
fi

# 确保新登录 shell 可以找到 Node.js 命令及用户级 libatomic。
if ! grep -Fq '$HOME/.local/bin' "$HOME/.profile" 2>/dev/null; then
  printf '\n# 用户级开发工具\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.profile"
fi
if [ -d "$LIBATOMIC_DIR" ]; then
  if ! grep -Fq "$LIBATOMIC_DIR" "$HOME/.profile" 2>/dev/null; then
    printf 'export LD_LIBRARY_PATH="%s:${LD_LIBRARY_PATH:-}"\n' "$LIBATOMIC_DIR" >> "$HOME/.profile"
  fi
  export LD_LIBRARY_PATH="$LIBATOMIC_DIR:${LD_LIBRARY_PATH:-}"
fi

# 验证 Node.js、npm 和 npx。
echo "正在验证 Node.js 安装..."
"$BIN_DIR/node" --version
"$BIN_DIR/npm" --version
"$BIN_DIR/npx" --version

# 打印安装或更新结果。
echo
echo "Node.js v${NODE_VERSION} install or update 完成。"
echo "npm 和 npx 已一并安装，命令位于 $BIN_DIR。"
echo "请重新登录 shell 或执行 source ~/.profile，然后运行：node --version"