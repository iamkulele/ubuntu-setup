#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

info "Installing base development packages..."

sudo apt update
sudo apt upgrade -y

sudo apt install -y \
  build-essential make cmake pkg-config \
  gcc g++ clang lldb gdb \
  git git-lfs pre-commit gh \
  ca-certificates gnupg lsb-release \
  software-properties-common \
  curl wget openssh-client openssh-server \
  unzip zip tar gzip xz-utils \
  jq yq neovim file \
  htop btop tmux zsh \
  ripgrep fd-find fzf tree \
  shellcheck shfmt \
  sqlite3 postgresql-client redis-tools \
  dnsutils iproute2 iputils-ping \
  net-tools netcat-openbsd mtr-tiny traceroute \
  tcpdump nmap lsof strace rsync \
  xclip pciutils usbutils \
  nvtop smartmontools lm-sensors

git lfs install

info "Base installation complete."
