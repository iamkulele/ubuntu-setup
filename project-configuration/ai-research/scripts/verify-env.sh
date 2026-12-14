#!/usr/bin/env bash
set -Eeuo pipefail

echo "===================================="
echo " Ubuntu AI Workstation Diagnostics"
echo "===================================="

echo
echo "[1] OS"
cat /etc/os-release | grep -E '^(NAME|VERSION)='

echo
echo "[2] CPU"
lscpu | grep -E 'Model name|CPU\(s\)|Thread'

echo
echo "[3] Memory"
free -h

echo
echo "[4] Storage"
df -h

echo
echo "[5] NVIDIA"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi
else
  echo "NVIDIA driver unavailable"
fi

echo
echo "[6] Docker"
if command -v docker >/dev/null 2>&1; then
  docker --version
  docker compose version
  docker info --format '{{.ServerVersion}}'
else
  echo "Docker unavailable"
fi

echo
echo "[7] Python / uv"
if command -v uv >/dev/null 2>&1; then
  uv --version
  uv python list
else
  echo "uv unavailable"
fi

echo
echo "[8] Git"
git --version

echo
echo "[9] Shell"
echo "$SHELL"

echo
echo "Diagnostics completed."
