#!/usr/bin/env bash
set -Eeuo pipefail

echo "==> Checking NVIDIA driver"

if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "NVIDIA driver is not ready. Install driver and reboot first."
  exit 1
fi

nvidia-smi

echo "==> Installing NVIDIA Container Toolkit"

sudo apt update

sudo apt install -y \
  ca-certificates \
  curl \
  gnupg2

sudo install -m 0755 -d /usr/share/keyrings

curl -fsSL \
  https://nvidia.github.io/libnvidia-container/gpgkey \
  | sudo gpg --dearmor --yes \
    -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

curl -fsSL \
  https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
  | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
  | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

sudo apt update

sudo apt install -y \
  nvidia-container-toolkit

sudo nvidia-ctk runtime configure --runtime=docker

sudo systemctl restart docker

echo "==> Testing GPU inside Docker"

# sudo docker run --rm --gpus all \
#   ubuntu:24.04 \
#   bash -c "apt-get update -qq && apt-get install -y -qq nvidia-smi >/dev/null 2>&1 || true; echo GPU container started"

sudo docker run --rm --gpus all \
  nvidia/cuda:12.8.1-base-ubuntu24.04 \
  nvidia-smi
