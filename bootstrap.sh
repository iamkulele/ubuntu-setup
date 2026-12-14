#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

run_step() {
  local category="$1"
  local script="$2"

  echo
  echo "========================================"
  echo "Running: $script"
  echo "========================================"

  bash "$SCRIPT_DIR/$category/$script"
}

run_step "install-scripts" "00-base.sh"
run_step "install-scripts" "10-mise.sh"
run_step "install-scripts" "11-zoxide.sh"
run_step "install-scripts" "12-starship.sh"
run_step "install-scripts" "20-python.sh"
run_step "install-scripts" "30-rust.sh"
run_step "install-scripts" "60-cpp.sh"
run_step "install-scripts" "80-docker.sh"

info
info "Base installation complete."
