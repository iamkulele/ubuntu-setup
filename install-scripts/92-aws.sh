#!/usr/bin/env bash
set -Eeuo pipefail

ARCH="$(uname -m)"

case "$ARCH" in
  x86_64) AWS_ARCH="x86_64" ;;
  aarch64|arm64) AWS_ARCH="aarch64" ;;
  *)
    echo "Unsupported architecture: $ARCH"
    exit 1
    ;;
esac

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL \
  "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" \
  -o "$TMP_DIR/awscliv2.zip"

unzip -q "$TMP_DIR/awscliv2.zip" -d "$TMP_DIR"
sudo "$TMP_DIR/aws/install" --update

aws --version

echo << 'EOF'
# Please finish following config:
# aws configure sso
# aws sso login
# aws sts get-caller-identity
EOF
