#!/usr/bin/env bash
set -euo pipefail

# 此总脚本面向 Ubuntu，并要求由普通用户运行。
if [ "${EUID}" -eq 0 ]; then
  echo "错误：请使用普通用户运行此脚本，不要直接使用 root。" >&2
  exit 1
fi
. /etc/os-release
if [ "${ID:-}" != "ubuntu" ]; then
  echo "错误：此脚本仅支持 Ubuntu，当前系统为 ${PRETTY_NAME:-unknown}。" >&2
  exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
  echo "错误：系统未安装 sudo，请先由管理员安装并授权当前用户。" >&2
  exit 1
fi

# 获取总脚本所在目录，确保可以从任意工作目录运行。
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# 按预定顺序列出各运行时及其具体安装或更新脚本。
COMPONENTS=(
  "Docker Engine|scripts/01-install-docker-or-update.sh"
  "Go|scripts/02-install-go-or-update.sh"
  "Python|scripts/03-install-python-or-update.sh"
  "Node.js|scripts/04-install-node-or-update.sh"
  "CLI Environment|scripts/05-install-cli-environment-or-update.sh"
)

# 在开始前确认所有具体脚本都存在，避免执行到中途才发现缺失。
for component in "${COMPONENTS[@]}"; do
  name="${component%%|*}"
  script="${component#*|}"
  if [ ! -f "$SCRIPT_DIR/$script" ]; then
    echo "错误：未找到 $name 脚本：$SCRIPT_DIR/$script" >&2
    exit 1
  fi
done

# 安装精简版 Ubuntu 云服务器可能缺少的共享下载、校验和解压工具。
echo "正在准备 Ubuntu 通用安装依赖，需要 sudo 权限。"
sudo -v
sudo apt update
sudo apt install -y ca-certificates curl xz-utils

# 逐一调用具体脚本；任何步骤失败时立即停止，保留原始退出状态。
echo "即将依次执行 Docker Engine、Go、Python 和 Node.js 的 install or update。"
echo "CLI Environment（Zsh 及相关配置）为可选步骤，执行前会单独询问，默认跳过。"
for component in "${COMPONENTS[@]}"; do
  name="${component%%|*}"
  script="${component#*|}"

  # CLI Environment 会修改默认 Shell、~/.zshrc、Starship 与 Fastfetch 配置。
  # 只有用户明确输入 y 或 yes 时才执行；直接按 Enter 和非交互运行均默认跳过。
  if [ "$name" = "CLI Environment" ]; then
    cli_answer=""
    if [ -t 0 ]; then
      read -r -p "是否安装或更新 Zsh 及相关 CLI 配置？[y/N] " cli_answer || true
    else
      echo "当前为非交互运行，默认跳过 Zsh 及相关 CLI 配置。"
    fi

    case "$cli_answer" in
      y|Y|yes|Yes|YES)
        echo "已选择处理 Zsh 及相关 CLI 配置。"
        ;;
      *)
        echo "已跳过 Zsh 及相关 CLI 配置。"
        continue
        ;;
    esac
  fi

  echo
  echo "============================================================"
  echo "开始处理：$name"
  echo "调用脚本：$SCRIPT_DIR/$script"
  echo "============================================================"

  if bash "$SCRIPT_DIR/$script"; then
    echo "$name install or update 完成。"
  else
    status=$?
    echo "错误：$name install or update 失败，退出状态为 $status。" >&2
    exit "$status"
  fi
done

# 所有具体脚本均成功后打印汇总提示。
echo
echo "============================================================"
echo "所有已选择的组件均已处理完成。"
echo "请重新登录 shell 或执行 source ~/.profile，再验证相关命令。"
echo "Docker group 权限需要重新登录，或运行 newgrp docker 后生效。"
echo "============================================================"