#!/usr/bin/env bash
set -u

check() {
  local name="$1"
  shift

  printf "%-18s" "$name"

  if command -v "$1" >/dev/null 2>&1; then
    "$@" 2>&1 | head -n 1 || true
  else
    echo "NOT INSTALLED"
  fi
}

echo "===== SYSTEM ====="
cat /etc/os-release | grep PRETTY_NAME
uname -r
systemctl is-system-running || true

echo
echo "===== DEVELOPMENT ====="
check git git --version
check mise mise --version
check python python --version
check uv uv --version
check go go version
check node node --version

echo
echo "===== INFRA ====="
check terraform terraform version
check tofu tofu version
check terragrunt terragrunt --version
check packer packer version
check ansible ansible --version

echo
echo "===== CONTAINERS ====="
check docker docker version --format '{{.Client.Version}}'
check compose docker compose version

echo
echo "===== KUBERNETES ====="
check kubectl kubectl version --client
check helm helm version --short
check kind kind version
check k9s k9s version

echo
echo "===== SECURITY ====="
check trivy trivy --version
check checkov checkov --version
check gitleaks gitleaks version

echo
echo "===== CLOUD ====="
check aws aws --version
