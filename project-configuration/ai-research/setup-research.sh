#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

info "==> Configuring AI research environment"

DATA_ROOT="${DATA_ROOT:-$HOME/data}"

mkdir -p \
  "$DATA_ROOT/datasets" \
  "$DATA_ROOT/models/huggingface" \
  "$DATA_ROOT/models/torch" \
  "$DATA_ROOT/checkpoints" \
  "$DATA_ROOT/experiments" \
  "$DATA_ROOT/logs"

# Configure cache directories
mkdir -p "$HOME/.config/environment.d"

cat > "$HOME/.config/environment.d/ai-research.conf" <<EOF
HF_HOME=$DATA_ROOT/models/huggingface
TORCH_HOME=$DATA_ROOT/models/torch
HF_HUB_CACHE=$DATA_ROOT/models/huggingface/hub
EOF

# Add user environment to shell config
SHELL_CONFIG="$HOME/.zshrc"
touch "$SHELL_CONFIG"

if ! grep -q 'AI_RESEARCH_ENV' "$SHELL_CONFIG"; then
  cat >> "$SHELL_CONFIG" <<EOF

# AI_RESEARCH_ENV
export DATA_ROOT="${DATA_ROOT:-$HOME/data}"
export HF_HOME="$DATA_ROOT/models/huggingface"
export HF_HUB_CACHE="$HF_HOME/hub"
export TORCH_HOME="$DATA_ROOT/models/torch"
export JUPYTER_CONFIG_DIR="$HOME/.config/jupyter"
EOF
fi

info "==> AI research directories configured"
info "DATA_ROOT=$DATA_ROOT"

mkdir -p ~/workspace/research
cd ~/workspace/research

uv init my-llm-project --python 3.12

cd my-llm-project

uv add \
  numpy \
  pandas \
  scipy \
  matplotlib \
  seaborn \
  scikit-learn \
  transformers \
  datasets \
  accelerate \
  peft \
  safetensors \
  huggingface_hub \
  jupyterlab \
  ipykernel \
  tensorboard \
  mlflow \
  hf

uv add --dev \
  ruff \
  pytest \
  pytest-cov \
  mypy \
  pre-commit

info "==> AI research project 'my-llm-project' configured"

uv pip install \
  torch torchvision torchaudio \
  --index-url https://download.pytorch.org/whl/cu128

uv run python scripts/check_gpu.py

info "==> Pytorch is configured"

info "Please login huggingface:"
uv run hf auth login


