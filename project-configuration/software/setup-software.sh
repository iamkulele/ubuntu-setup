#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

info "==> Configuring software environment"

mkdir -p \
  "$HOME/workspace/projects" \
  "$HOME/workspace/backend" \
  "$HOME/workspace/frontend" \
  "$HOME/workspace/fullstack" \
  "$HOME/workspace/opensource" \
  "$HOME/workspace/sandbox" \
  "$HOME/.local/bin" \
  "$HOME/.config"
cd "$HOME/workspace/projects"

uv init --package --python 3.12

uv add \
  fastapi \
  uvicorn \
  pydantic \
  pydantic-settings \
  sqlalchemy \
  alembic \
  psycopg \
  redis

uv add --dev \
  pytest \
  pytest-cov \
  httpx \
  ruff \
  mypy \
  pre-commit
