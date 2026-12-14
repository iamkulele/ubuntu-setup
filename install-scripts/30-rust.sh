#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

curl --proto '=https' \
  --tlsv1.2 \
  -sSf https://sh.rustup.rs | sh -s -- -y

# 2. 将初始化配置写入 ~/.zshrc（幂等处理，避免重复添加）
ZSHRC="$HOME/.zshrc"
LOCAL_BIN_DIR='export PATH="$HOME/.cargo/bin:$PATH"'

if [ -f "$ZSHRC" ]; then
  if ! grep -qF "$LOCAL_BIN_DIR" "$ZSHRC"; then
    printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
  fi
elif [ ! -f "$ZSHRC" ]; then
  printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
fi

source "$HOME/.cargo/env"

rustup component add \
  rustfmt \
  clippy

rustc --version
cargo --version

info "Installing rust development packages..."
