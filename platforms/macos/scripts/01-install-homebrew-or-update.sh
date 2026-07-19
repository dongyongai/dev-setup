#!/usr/bin/env bash
set -euo pipefail

# Homebrew install or update：首次安装可能触发 Xcode Command Line Tools GUI。
if [ "$(uname -s)" != "Darwin" ]; then
  echo "错误：此脚本仅支持 macOS。" >&2
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "未检测到 Xcode Command Line Tools。"
  echo "请执行 xcode-select --install，并在图形界面完成安装后重新运行脚本。"
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "正在安装 Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
else
  echo "已检测到 Homebrew，正在更新 repository metadata..."
  brew update
fi

brew --version | head -n 1
