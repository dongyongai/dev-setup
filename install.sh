#!/usr/bin/env bash
set -euo pipefail

# 跨平台入口：Linux/WSL 进入 Ubuntu 流程，Darwin 进入 macOS 流程。
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname -s)" in
  Darwin)
    exec bash "$ROOT_DIR/platforms/macos/install-or-update-all.sh"
    ;;
  Linux)
    if [ ! -r /etc/os-release ]; then
      echo "错误：无法识别当前 Linux distribution。" >&2
      exit 1
    fi
    . /etc/os-release
    if [ "${ID:-}" != "ubuntu" ]; then
      echo "错误：当前仅支持 Ubuntu；检测到 ${PRETTY_NAME:-unknown}。" >&2
      exit 1
    fi
    exec bash "$ROOT_DIR/platforms/ubuntu/install-or-update-all.sh"
    ;;
  *)
    echo "错误：Windows 请在 PowerShell 中运行 platforms/windows/install-or-update-all.ps1。" >&2
    exit 1
    ;;
esac
