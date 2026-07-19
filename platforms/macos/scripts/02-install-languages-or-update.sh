#!/usr/bin/env bash
set -euo pipefail

# 通过 Homebrew 安装或更新最新 stable Go、Python 与 Node.js。
if ! command -v brew >/dev/null 2>&1; then
  echo "错误：请先运行 01-install-homebrew-or-update.sh。" >&2
  exit 1
fi

for formula in go python node; do
  if ! brew list --formula "$formula" >/dev/null 2>&1; then
    echo "正在安装 $formula..."
    brew install "$formula"
  elif brew outdated --formula "$formula" | grep -qx "$formula"; then
    echo "正在更新 $formula..."
    brew upgrade "$formula"
  else
    echo "$formula 已是 Homebrew repository 中的最新版本。"
  fi
done

go version
python3 --version
node --version
npm --version
