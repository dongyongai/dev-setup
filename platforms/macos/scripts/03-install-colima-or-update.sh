#!/usr/bin/env bash
set -euo pipefail

# 使用 Homebrew 安装或更新 Colima、Docker CLI 与 Docker Compose。
if ! command -v brew >/dev/null 2>&1; then
  echo "错误：请先安装 Homebrew。" >&2
  exit 1
fi

for formula in colima docker docker-compose; do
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

# 首次运行会创建并启动 Colima VM；已有实例只需确保它正在运行。
if colima status >/dev/null 2>&1; then
  echo "Colima 已在运行。"
else
  colima start
fi

colima version
docker version
docker-compose version

echo "Colima Docker environment install or update 已完成。"
