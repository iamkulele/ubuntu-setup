#!/usr/bin/env bash
set -Eeuo pipefail

echo "==> Checking NVIDIA GPU"

if ! lspci | grep -qi nvidia; then
  echo "No NVIDIA GPU detected."
  exit 1
fi

sudo apt update
sudo apt install -y ubuntu-drivers-common

echo "==> Recommended NVIDIA driver:"
ubuntu-drivers devices

read -r -p "Install Ubuntu recommended NVIDIA driver? [y/N] " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then
  sudo ubuntu-drivers install --recommended
  echo "Driver installed. Reboot required."
  echo "Run: sudo reboot"
else
  echo "Skipped. Select a compatible driver manually."
fi
