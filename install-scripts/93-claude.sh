#!/usr/bin/env bash
set -Eeuo pipefail

# Install Claude
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash -s -- -y
fi
