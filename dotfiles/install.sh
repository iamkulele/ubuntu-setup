#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
DRY_RUN="${DRY_RUN:-0}"

link_item() {
  local src="$1"
  local dst="$2"

  if [ ! -e "$src" ] && [ ! -L "$src" ]; then
    echo "[SKIP] 源路径不存在: $src"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  # 已经是目标软链接，直接跳过
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "[OK]   已链接: $dst -> $src"
    return 0
  fi

  if [ "$DRY_RUN" = "1" ]; then
    echo "[DRY]  将链接: $dst -> $src"
    return 0
  fi

  # 若目标已存在（普通文件、目录或旧软链），先移入备份目录
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP_DIR"
    echo "[BAK]  备份原有: $dst -> $BACKUP_DIR/"
    mv "$dst" "$BACKUP_DIR/"
  fi

  ln -s "$src" "$dst"
  echo "[LINK] 创建链接: $dst -> $src"
}

init_local_template() {
  local example="$1"
  local target="$2"

  if [ ! -f "$target" ] && [ -f "$example" ]; then
    if [ "$DRY_RUN" = "1" ]; then
      echo "[DRY]  生成本地模板: $target"
    else
      mkdir -p "$(dirname "$target")"
      cp "$example" "$target"
      echo "[INIT] 已生成本地文件（请填入真实配置）: $target"
    fi
  fi
}

# 1. 顶层 home/* 映射到 $HOME
for src in "$REPO_DIR"/home/.*; do
  base="$(basename "$src")"
  [ "$base" = "." ] || [ "$base" = ".." ] && continue
  link_item "$src" "$HOME/$base"
done

# 2. config/* 映射到 $HOME/.config/*
if [ -d "$REPO_DIR/config" ]; then
  for src in "$REPO_DIR"/config/*; do
    [ -e "$src" ] || continue
    base="$(basename "$src")"
    link_item "$src" "$HOME/.config/$base"
  done
fi

# 3. 初始化本地配置文件（仅在目标不存在时复制模板）
init_local_template "$REPO_DIR/local/gitconfig.local.example" "$HOME/.gitconfig.local"
init_local_template "$REPO_DIR/local/zshrc.local.example" "$HOME/.zshrc.local"
init_local_template "$REPO_DIR/local/env.local.example" "$HOME/.config/dotfiles/env.local"
