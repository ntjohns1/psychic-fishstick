#!/bin/bash
# Startup script for ML instances. Templated by Terraform — do not run directly.
# Variables in ${...} are substituted by templatefile() before deployment.
set -euo pipefail

LOG_FILE="/var/log/ml-startup.log"
exec >> "$LOG_FILE" 2>&1

echo "[$(date)] ML startup script starting"

SSH_USER="${ssh_user}"
GCP_PROJECT_ID="${project_id}"
KAGGLE_SECRET_NAME="${kaggle_secret_name}"
GCS_BUCKET_NAME="${gcs_bucket_name}"
AUTO_SHUTDOWN_MINUTES="${auto_shutdown_minutes}"

# ── 1. Pull Kaggle credentials from Secret Manager ────────────────────────────
echo "[$(date)] Fetching Kaggle credentials from Secret Manager"
KAGGLE_JSON=$(gcloud secrets versions access latest \
  --secret="$KAGGLE_SECRET_NAME" \
  --project="$GCP_PROJECT_ID" 2>/dev/null || echo "")

if [ -n "$KAGGLE_JSON" ]; then
  mkdir -p "/home/$SSH_USER/.config/kaggle"
  echo "$KAGGLE_JSON" > "/home/$SSH_USER/.config/kaggle/kaggle.json"
  chmod 600 "/home/$SSH_USER/.config/kaggle/kaggle.json"
  chown -R "$SSH_USER:$SSH_USER" "/home/$SSH_USER/.config/kaggle"
  echo "[$(date)] Kaggle credentials installed"
else
  echo "[$(date)] WARNING: Could not fetch Kaggle credentials — secret may not exist yet"
fi

# ── 2. Install Python tooling ─────────────────────────────────────────────────
echo "[$(date)] Installing Python packages"
pip install --quiet --upgrade kaggle google-cloud-storage 2>/dev/null || true

# ── 3. Mount GCS bucket via gcsfuse ──────────────────────────────────────────
# gcsfuse is pre-installed on Deep Learning VM images
echo "[$(date)] Mounting GCS bucket $GCS_BUCKET_NAME at /mnt/gcs-ml"
mkdir -p /mnt/gcs-ml

if ! mountpoint -q /mnt/gcs-ml; then
  gcsfuse --implicit-dirs \
    --file-mode=0664 \
    --dir-mode=0775 \
    --uid="$(id -u $SSH_USER)" \
    --gid="$(id -g $SSH_USER)" \
    "$GCS_BUCKET_NAME" /mnt/gcs-ml
  echo "[$(date)] GCS bucket mounted at /mnt/gcs-ml"
else
  echo "[$(date)] GCS bucket already mounted"
fi

# ── 4. Auto-shutdown daemon ───────────────────────────────────────────────────
# Polls nvidia-smi every 5 minutes. Shuts down after AUTO_SHUTDOWN_MINUTES of
# GPU utilization below 5% — catches idle interactive sessions and finished jobs.
cat > /usr/local/bin/auto-shutdown.sh << SHUTDOWN_SCRIPT
#!/bin/bash
IDLE_THRESHOLD=5
CHECK_INTERVAL=300
MAX_IDLE_CHECKS=\$(( $AUTO_SHUTDOWN_MINUTES * 60 / CHECK_INTERVAL ))
idle_count=0
LOG=/var/log/auto-shutdown.log

echo "[\$(date)] Auto-shutdown daemon started (threshold: $AUTO_SHUTDOWN_MINUTES min idle)" >> "\$LOG"

while true; do
  sleep \$CHECK_INTERVAL
  GPU_UTIL=\$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1 || echo "0")
  GPU_UTIL=\${GPU_UTIL//[^0-9]/}
  GPU_UTIL=\${GPU_UTIL:-0}

  if [ "\$GPU_UTIL" -lt "\$IDLE_THRESHOLD" ]; then
    idle_count=\$((idle_count + 1))
    echo "[\$(date)] Idle \$idle_count/\$MAX_IDLE_CHECKS (GPU: \${GPU_UTIL}%)" >> "\$LOG"
    if [ "\$idle_count" -ge "\$MAX_IDLE_CHECKS" ]; then
      echo "[\$(date)] Idle threshold reached — shutting down" >> "\$LOG"
      shutdown -h now
    fi
  else
    if [ "\$idle_count" -gt 0 ]; then
      echo "[\$(date)] GPU active at \${GPU_UTIL}% — resetting idle counter" >> "\$LOG"
    fi
    idle_count=0
  fi
done
SHUTDOWN_SCRIPT

chmod +x /usr/local/bin/auto-shutdown.sh
nohup /usr/local/bin/auto-shutdown.sh &
echo $! > /var/run/auto-shutdown.pid
echo "[$(date)] Auto-shutdown daemon started (PID $(cat /var/run/auto-shutdown.pid))"

# ── 5. Helper function available in SSH sessions ──────────────────────────────
cat > "/home/$SSH_USER/.kaggle_helpers" << 'HELPERS'
# Source this file or add to ~/.bashrc for Kaggle helpers

# Download a Kaggle competition dataset, skipping if already in GCS
kaggle_get_competition() {
  local competition="$1"
  local dest="/mnt/gcs-ml/datasets/competitions/$competition"
  if [ -d "$dest" ] && [ "$(ls -A "$dest" 2>/dev/null)" ]; then
    echo "Dataset already cached at $dest"
    return 0
  fi
  mkdir -p "$dest"
  kaggle competitions download -c "$competition" -p "$dest"
  echo "Downloaded $competition to $dest"
}

# Download a Kaggle dataset, skipping if already in GCS
kaggle_get_dataset() {
  local dataset="$1"   # format: owner/dataset-name
  local name="${dataset##*/}"
  local dest="/mnt/gcs-ml/datasets/$name"
  if [ -d "$dest" ] && [ "$(ls -A "$dest" 2>/dev/null)" ]; then
    echo "Dataset already cached at $dest"
    return 0
  fi
  mkdir -p "$dest"
  kaggle datasets download -d "$dataset" -p "$dest" --unzip
  echo "Downloaded $dataset to $dest"
}
HELPERS

chown "$SSH_USER:$SSH_USER" "/home/$SSH_USER/.kaggle_helpers"

# Append sourcing to .bashrc if not already there
if ! grep -q ".kaggle_helpers" "/home/$SSH_USER/.bashrc" 2>/dev/null; then
  echo "source ~/.kaggle_helpers" >> "/home/$SSH_USER/.bashrc"
fi

# ── 6. Environment-specific extra commands ────────────────────────────────────
${startup_script_extra}

echo "[$(date)] ML startup script complete — instance ready"
