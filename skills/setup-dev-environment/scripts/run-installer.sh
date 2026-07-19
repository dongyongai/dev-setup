#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../../.." && pwd)"

if [ ! -f "$REPO_ROOT/install.sh" ]; then
  CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
  REPO_ROOT="$CACHE_HOME/dev-setup"
  if [ ! -d "$REPO_ROOT/.git" ]; then
    command -v git >/dev/null 2>&1 || {
      echo "错误：需要 Git 才能获取 dev-setup repository。" >&2
      exit 1
    }
    mkdir -p "$CACHE_HOME"
    git clone --depth 1 https://github.com/dongyongai/dev-setup.git "$REPO_ROOT"
  fi
fi

case "$(uname -s)" in
  Darwin|Linux) exec bash "$REPO_ROOT/install.sh" ;;
  *)
    echo "Windows 请运行 repository 中的 platforms/windows/install-or-update-all.ps1。" >&2
    exit 1
    ;;
esac
