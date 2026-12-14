#!/usr/bin/env bash
set -Eeuo pipefail

read -rp "Git user.name: " GIT_NAME
read -rp "Git user.email: " GIT_EMAIL

git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global fetch.prune true
git config --global core.autocrlf input
git config --global core.eol lf
git config --global core.editor nvim

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
  ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$HOME/.ssh/id_ed25519"
fi

chmod 600 "$HOME/.ssh/id_ed25519"
chmod 644 "$HOME/.ssh/id_ed25519.pub"

cat >> "$HOME/.ssh/config" <<'EOF'
Host *
  ServerAliveInterval 60
  ServerAliveCountMax 3
  AddKeysToAgent yes
  IdentitiesOnly yes

Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
EOF

chmod 600 "$HOME/.ssh/config"

echo
echo "Public SSH key:"
cat "$HOME/.ssh/id_ed25519.pub"
echo
echo "Add this key to your Git hosting account."
