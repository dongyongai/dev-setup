#!/usr/bin/env bash
set -euo pipefail

# macOS 总管脚本：由普通用户运行，不使用 sudo 执行 Homebrew。
if [ "$(uname -s)" != "Darwin" ]; then
  echo "错误：此脚本仅支持 macOS。" >&2
  exit 1
fi
if [ "${EUID}" -eq 0 ]; then
  echo "错误：请使用普通用户运行，不要使用 root。" >&2
  exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "即将安装或更新 Homebrew、Go、Python 与 Node.js。"
bash "$SCRIPT_DIR/scripts/01-install-homebrew-or-update.sh"
bash "$SCRIPT_DIR/scripts/02-install-languages-or-update.sh"

# 使用 Colima 管理 Docker runtime；安装 Docker CLI 与 Docker Compose。
bash "$SCRIPT_DIR/scripts/03-install-colima-or-update.sh"

# CLI 配置会修改 ~/.zshrc、Starship，并安装 Font；默认跳过。
cli_answer=""
if [ -t 0 ]; then
  read -r -p "是否安装或更新 Zsh、Starship、Yazi 及相关 CLI 配置？[y/N] " cli_answer || true
fi
case "$cli_answer" in
  y|Y|yes|Yes|YES)
    bash "$SCRIPT_DIR/scripts/04-install-cli-environment-or-update.sh"
    ;;
  *)
    echo "已跳过 Zsh 及相关 CLI 配置。"
    ;;
esac

echo
echo "macOS 上所有已选择的组件均已处理完成。"
