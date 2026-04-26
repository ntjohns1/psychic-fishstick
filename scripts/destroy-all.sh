#!/bin/bash
# Destroy all ML cloud resources. GCS data is preserved by default.
# Usage: ./scripts/destroy-all.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> This will destroy all ML compute instances and attached disks."
echo "    GCS bucket data (datasets, models) will be PRESERVED."
echo ""
read -r -p "Type 'destroy' to confirm: " CONFIRM

if [ "$CONFIRM" != "destroy" ]; then
  echo "Aborted."
  exit 0
fi

# Destroy training environment first
TRAINING_DIR="$SCRIPT_DIR/../environments/training"
if [ -f "$TRAINING_DIR/terraform.tfvars" ]; then
  echo ""
  echo "==> Destroying training environment..."
  cd "$TRAINING_DIR"
  terraform destroy -var-file="terraform.tfvars" -auto-approve
else
  echo "==> Skipping training environment (terraform.tfvars not found)"
fi

# Destroy dev environment
DEV_DIR="$SCRIPT_DIR/../environments/dev"
if [ -f "$DEV_DIR/terraform.tfvars" ]; then
  echo ""
  echo "==> Destroying dev environment..."
  cd "$DEV_DIR"
  terraform destroy -var-file="terraform.tfvars" -auto-approve
else
  echo "==> Skipping dev environment (terraform.tfvars not found)"
fi

echo ""
echo "==> All compute resources destroyed. GCS data preserved."
echo "    Verify with: gcloud compute instances list"
