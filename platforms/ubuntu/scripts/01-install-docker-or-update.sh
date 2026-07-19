#!/usr/bin/env bash
set -euo pipefail

# 此脚本面向 Ubuntu，由普通用户运行；系统级操作会通过 sudo 提权。
if [ "${EUID}" -eq 0 ]; then
  echo "错误：请使用普通用户运行此脚本，不要直接使用 root。" >&2
  exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
  echo "错误：系统未安装 sudo，请先由管理员安装并授权当前用户。" >&2
  exit 1
fi

# 读取当前 Ubuntu 版本代号及 DEB 架构，避免绑定 Noble 或 amd64。
. /etc/os-release
if [ "${ID:-}" != "ubuntu" ]; then
  echo "错误：此脚本仅支持 Ubuntu，当前系统为 ${PRETTY_NAME:-unknown}。" >&2
  exit 1
fi
UBUNTU_CODENAME="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
DEB_ARCH="$(dpkg --print-architecture)"
if [ -z "$UBUNTU_CODENAME" ]; then
  echo "错误：无法读取 Ubuntu codename。" >&2
  exit 1
fi

# 提前验证 sudo 权限，后续安装过程中复用凭据缓存。
echo "Docker Engine 安装或更新需要 sudo 权限。"
sudo -v

# 更新软件索引，并安装添加 Docker 官方仓库所需的基础工具。
sudo apt update
sudo apt install -y ca-certificates curl

# 创建 APT 密钥目录，下载 Docker 官方 GPG 密钥并确保 APT 可以读取。
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 使用当前 Ubuntu codename 和 DEB 架构配置 Docker 官方 stable 仓库。
TEMP_SOURCE="$(mktemp)"
trap 'rm -f "$TEMP_SOURCE"' EXIT
cat > "$TEMP_SOURCE" <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $UBUNTU_CODENAME
Components: stable
Architectures: $DEB_ARCH
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo install -m 0644 "$TEMP_SOURCE" /etc/apt/sources.list.d/docker.sources

# 记录更新前版本；未安装时保持为空。
CURRENT_VERSION=""
if command -v docker >/dev/null 2>&1; then
  CURRENT_VERSION="$(docker --version 2>/dev/null || true)"
fi

# 安装或更新 Docker Engine、CLI、containerd、Buildx 和 Compose plugin。
sudo apt update
sudo apt install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

# Ubuntu 软件包默认配置开机启动；仅在当前服务未运行时启动 Docker。
if ! sudo systemctl is-active --quiet docker.service; then
  sudo systemctl start docker.service
fi

# 确保 docker group 存在，并加入当前普通用户以实现无需 sudo 运行 Docker。
# 安全提示：docker group 成员拥有等同 root 的权限。
sudo groupadd -f docker
sudo usermod -aG docker "$USER"

# 如果此前通过 sudo 运行过 Docker，修复当前用户 ~/.docker 的所有权和权限。
if [ -d "$HOME/.docker" ]; then
  sudo chown -R "$USER:$USER" "$HOME/.docker"
  sudo chmod -R g+rwx "$HOME/.docker"
fi

# 显示安装后的 Docker Engine、Buildx 和 Compose plugin 版本。
echo "正在验证 Docker Engine 安装..."
sudo docker version
sudo docker buildx version
sudo docker compose version

# 临时使用新的 docker group 身份，验证无需 sudo 访问 Docker daemon。
sg docker -c 'docker run --rm hello-world'

# 打印安装或更新结果及重新登录提示。
echo
if [ -n "$CURRENT_VERSION" ]; then
  echo "Docker Engine install or update 完成；更新前版本：$CURRENT_VERSION"
else
  echo "Docker Engine 安装完成。"
fi
echo "已为用户 $USER 配置无需 sudo 的 Docker 访问权限。"
echo "请重新登录 shell（或运行 newgrp docker），然后执行："
echo "  docker run --rm hello-world"