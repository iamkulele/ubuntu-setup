#!/usr/bin/env bash
set -Eeuo pipefail

sudo apt update
sudo apt install -y ansible

export PATH="$HOME/.local/bin:$PATH"

if ! command -v uv >/dev/null 2>&1; then
  echo "uv is missing. Run 10-runtime.sh first."
  exit 1
fi

uv tool install checkov
uv tool install pre-commit

echo "Automation and security tools installed."
ansible --version
checkov --version
pre-commit --version
