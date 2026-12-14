#!/usr/bin/env bash
set -Eeuo pipefail

if ! command -v uv >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

export PATH="$HOME/.local/bin:$PATH"

uv python install 3.12 3.13

# Global CLI tools
uv tool install ruff
uv tool install pre-commit

uv --version
uv python list
ruff --version
pre-commit --version
