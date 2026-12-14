#!/usr/bin/env bash
set -Eeuo pipefail

# Install Starship
if ! command -v starship >/dev/null 2>&1; then
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y
fi

# 2. 将初始化配置写入 ~/.zshrc（幂等处理，避免重复添加）
ZSHRC="$HOME/.zshrc"
INIT_LINE='eval "$(starship init zsh)"'

if [ -f "$ZSHRC" ] && ! grep -qF "$INIT_LINE" "$ZSHRC"; then
  printf '\n# Initialize starship\n%s\n' "$INIT_LINE" >> "$ZSHRC"
elif [ ! -f "$ZSHRC" ]; then
  printf '# Initialize starship\n%s\n' "$INIT_LINE" > "$ZSHRC"
fi
