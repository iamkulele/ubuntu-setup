#!/usr/bin/env bash
set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

info "==> Configuring Infra environment"

mkdir -p ~/workspace/{infra,platform,sre,cloud,kubernetes,automation,sandbox}
mkdir -p ~/workspace/infra/{terraform/{modules,environments/{dev,staging,production}},opentofu,terragrunt}
mkdir -p ~/workspace/platform/{kubernetes/{clusters,namespaces,helm},argocd,observability}
mkdir -p ~/workspace/automation/{ansible/{inventories,playbooks,roles},packer}
mkdir -p ~/workspace/cloud/{aws,azure,gcp}
mkdir -p ~/workspace/infra-bootstrap/scripts
mkdir -p ~/.config ~/.local/bin
cd ~/workspace/infra-bootstrap

#!/usr/bin/env bash
set -Eeuo pipefail

export PATH="$HOME/.local/bin:$PATH"

if ! command -v mise >/dev/null 2>&1; then
  echo "mise is missing. Run 10-runtime.sh first."
  exit 1
fi

# IaC
mise use -g terraform@latest
mise use -g opentofu@latest
mise use -g terragrunt@latest
mise use -g packer@latest

# Kubernetes
mise use -g kubectl@latest
mise use -g helm@latest
mise use -g kind@latest
mise use -g k9s@latest

# Container tooling
mise use -g hadolint@latest

# Security / supply chain
mise use -g trivy@latest
mise use -g gitleaks@latest

echo "Infra tools installed."

# code --install-extension ms-vscode-remote.remote-wsl
# code --install-extension ms-azuretools.vscode-docker
# code --install-extension hashicorp.terraform
# code --install-extension ms-kubernetes-tools.vscode-kubernetes-tools
# code --install-extension redhat.ansible
# code --install-extension ms-python.python
# code --install-extension golang.go
# code --install-extension redhat.vscode-yaml
# code --install-extension tamasfe.even-better-toml
# code --install-extension editorconfig.editorconfig
# code --install-extension eamodio.gitlens
