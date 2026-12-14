#!/usr/bin/env bash
set -Eeuo pipefail

# Install zoxide
if ! command -v zoxide >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
fi

# 2. 将初始化配置写入 ~/.zshrc（幂等处理，避免重复添加）
ZSHRC="$HOME/.zshrc"
INIT_LINE='eval "$(zoxide init zsh)"'
LOCAL_BIN_DIR='export PATH="$HOME/.local/bin:$PATH"'

if [ -f "$ZSHRC" ]; then
  if ! grep -qF "$LOCAL_BIN_DIR" "$ZSHRC"; then
    printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
  fi
  if ! grep -qF "$INIT_LINE" "$ZSHRC"; then
    printf '\n# Initialize zoxide\n%s\n' "$INIT_LINE" >> "$ZSHRC"
  fi
elif [ ! -f "$ZSHRC" ]; then
  printf '\n# Ensure ~/.local/bin is in PATH\n%s\n' "$LOCAL_BIN_DIR" >> "$ZSHRC"
  printf '# Initialize zoxide\n%s\n' "$INIT_LINE" > "$ZSHRC"
fi
