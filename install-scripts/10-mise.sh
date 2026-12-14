#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { printf '%b\n' "${GREEN}[INFO]${NC} $*"; }
warn()  { printf '%b\n' "${YELLOW}[WARN]${NC} $*" >&2; }
error() { printf '%b\n' "${RED}[ERROR]${NC} $*" >&2; exit 1; }

if ! command -v mise >/dev/null 2>&1; then
  info "Installing mise..."
  curl -fsSL https://mise.run | sh
fi

# 2. 将初始化配置写入 ~/.zshrc（幂等处理，避免重复添加）
ZSHRC="$HOME/.zshrc"
INIT_LINE='eval "$(mise activate zsh)"'
LOCAL_BIN_DIR='export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"'

if [ -f "$ZSHRC" ]; then
  if ! grep -qF "$LOCAL_BIN_DIR" "$ZSHRC"; then
    printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
  fi
  if ! grep -qF "$INIT_LINE" "$ZSHRC"; then
    printf '\n# Initialize mise\n%s\n' "$INIT_LINE" >> "$ZSHRC"
  fi
elif [ ! -f "$ZSHRC" ]; then
  printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
  printf '# Initialize mise\n%s\n' "$INIT_LINE" > "$ZSHRC"
fi

export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

# Install language runtimes
info "Installing runtimes via mise..."
mise use -g python@3.12
mise use -g node@lts
mise use -g go@latest
mise use -g java@temurin-21
mise use -g pnpm@latest
mise reshim

info "mise:   $(mise --version)"
info "Python: $(python --version 2>&1)"
info "Node:   $(node --version 2>&1)"
info "Go:     $(go version 2>&1)"
info "Java:   $(java --version 2>&1 | head -n 1)"
info "pnpm:   $(pnpm --version 2>&1)"
