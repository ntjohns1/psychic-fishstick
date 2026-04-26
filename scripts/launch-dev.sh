#!/bin/bash
# Spin up the dev ML instance and print the SSH command.
# Usage: ./scripts/launch-dev.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_DIR="$SCRIPT_DIR/../environments/dev"
TFVARS="$ENV_DIR/terraform.tfvars"

if [ ! -f "$TFVARS" ]; then
  echo "ERROR: $TFVARS not found."
  echo "Copy terraform.tfvars.example to terraform.tfvars and fill in your values."
  exit 1
fi

cd "$ENV_DIR"

echo "==> Applying dev environment..."
terraform apply -var-file="terraform.tfvars" -auto-approve

echo ""
echo "==> Instance is up. Connection details:"
terraform output -raw ssh_command
echo ""
echo ""
echo "==> To tail the startup log (wait ~60 seconds for startup to complete):"
terraform output -raw startup_log_command
echo ""
echo ""
echo "==> GCS bucket:"
terraform output -raw bucket_url
echo ""
echo ""
echo "==> When done, destroy to avoid disk charges:"
echo "    cd environments/dev && terraform destroy -var-file=terraform.tfvars"
