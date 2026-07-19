#!/usr/bin/env bash
set -euo pipefail

# 用户级命令目录；Python 由 uv 管理，不需要 sudo。
BIN_DIR="$HOME/.local/bin"

# 创建临时目录，脚本退出时自动清理 uv installer 和发布页面。
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

# 从 Python 官方 source releases 页面查询最新 Python 3 正式版。
echo "正在查询 Python 最新正式版..."
curl -fsSL --retry 3 -o "$TEMP_DIR/python-source.html" https://www.python.org/downloads/source/
PYTHON_VERSION="$(grep -m 1 -oE 'Latest Python 3 Release - Python [0-9]+\.[0-9]+\.[0-9]+' "$TEMP_DIR/python-source.html" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')"
if [ -z "$PYTHON_VERSION" ]; then
  echo "错误：无法从 Python 官方页面解析最新正式版。" >&2
  exit 1
fi

# 检测当前可用的 Python 3 版本，并判断是否需要安装或更新。
CURRENT_VERSION=""
if command -v python3 >/dev/null 2>&1; then
  CURRENT_VERSION="$(python3 -c 'import platform; print(platform.python_version())')"
fi
if [ -n "$CURRENT_VERSION" ] && [ "$(printf '%s\n%s\n' "$PYTHON_VERSION" "$CURRENT_VERSION" | sort -V | tail -n 1)" = "$CURRENT_VERSION" ]; then
  echo "当前 Python 版本为 ${CURRENT_VERSION}，最新正式版为 ${PYTHON_VERSION}，无需更新。"
  exit 0
fi
if [ -n "$CURRENT_VERSION" ]; then
  echo "检测到 Python ${CURRENT_VERSION}，将更新至 ${PYTHON_VERSION}。"
else
  echo "未检测到 Python，将安装 ${PYTHON_VERSION}。"
fi

# 下载并安装或更新 uv，供其管理用户级 Python 运行时。
echo "正在安装或更新 uv..."
curl -LsSf -o "$TEMP_DIR/uv-installer.sh" https://astral.sh/uv/install.sh
sh "$TEMP_DIR/uv-installer.sh"

# 使用 uv 安装最新 Python，并更新 python、python3 等默认命令。
echo "正在安装 Python ${PYTHON_VERSION}..."
"$BIN_DIR/uv" python install "$PYTHON_VERSION" --default

# 确保新登录 shell 可以从 PATH 中找到用户级命令。
if ! grep -Fq '$HOME/.local/bin' "$HOME/.profile" 2>/dev/null; then
  printf '\n# 用户级开发工具\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.profile"
fi

# 验证 Python、pip 和 uv。
echo "正在验证 Python 安装..."
"$BIN_DIR/python3" --version
"$BIN_DIR/python3" -m pip --version
"$BIN_DIR/uv" --version

# 打印安装或更新结果。
echo
echo "Python ${PYTHON_VERSION} install or update 完成。"
echo "Python 由 uv 管理，命令位于 $BIN_DIR。"
echo "请重新登录 shell 或执行 source ~/.profile，然后运行：python3 --version"