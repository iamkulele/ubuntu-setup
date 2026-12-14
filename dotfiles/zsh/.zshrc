# History
HISTSIZE=100000
SAVEHIST=100000
HISTFILE="$HOME/.zsh_history"

setopt HIST_IGNORE_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS

# Completion
autoload -Uz compinit
compinit

# mise
eval "$(mise activate zsh)"

# zoxide
eval "$(zoxide init zsh)"

# Starship
eval "$(starship init zsh)"

# PATH
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Python
export PYTHONDONTWRITEBYTECODE=1
export PYTHONUNBUFFERED=1

# uv
export UV_LINK_MODE=copy

# Aliases
alias ll='ls -lah'
alias la='ls -A'
alias c='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
alias gc='git commit'
alias gp='git push'

# Git
alias gs='git status'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'

# Docker
alias dc='docker compose'
alias dps='docker ps'
alias dcu='docker compose up -d'
alias dcd='docker compose down'

alias py='python'
alias fd='fdfind'
alias grep='rg'

# Kubernetes
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes'

# Terraform
alias tf='terraform'
alias tfi='terraform init'
alias tfp='terraform plan'
alias tfa='terraform apply'

# Network
alias ports='ss -tulpn'
alias myip='curl -4 https://ifconfig.me'

# Git editor
export EDITOR=nvim
export VISUAL=nvim
export PYTHONDONTWRITEBYTECODE=1
export PYTHONUNBUFFERED=1
