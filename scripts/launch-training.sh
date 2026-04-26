#!/bin/bash
# Spin up the training ML instance (A100) and print the SSH command.
# Usage: ./scripts/launch-training.sh
#
# NOTE: Requires PREEMPTIBLE_NVIDIA_A100_GPUS quota in us-central1.
# Request at: GCP Console -> IAM & Admin -> Quotas
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_DIR="$SCRIPT_DIR/../environments/training"
TFVARS="$ENV_DIR/terraform.tfvars"

if [ ! -f "$TFVARS" ]; then
  echo "ERROR: $TFVARS not found."
  echo "Copy terraform.tfvars.example to terraform.tfvars and fill in your values."
  exit 1
fi

cd "$ENV_DIR"

echo "==> Applying training environment (A100 — this may take a few minutes)..."
terraform apply -var-file="terraform.tfvars" -auto-approve

echo ""
echo "==> Training instance is up. Connection details:"
terraform output -raw ssh_command
echo ""
echo ""
echo "==> To tail the startup log (wait ~90 seconds for startup to complete):"
terraform output -raw startup_log_command
echo ""
echo ""
echo "==> GCS bucket (shared with dev):"
terraform output -raw bucket_url
echo ""
echo ""
echo "==> Auto-shutdown: instance will shut down after 120 min of GPU idle."
echo "==> When done early, destroy to avoid disk charges:"
echo "    cd environments/training && terraform destroy -var-file=terraform.tfvars"
