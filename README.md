# Personal Cloud ML Environment

Terraform-managed GCP infrastructure for on-demand ML experiments. Pay only when running — zero cost when idle. Designed to keep monthly spend comparable to amortizing a high-end ML rig.

## Cost Targets

| Environment | GPU | Est. cost/session | Target budget |
|---|---|---|---|
| `dev` | T4 (16GB) | ~$0.25–0.50/hr | $50/month |
| `training` | A100 (40GB) | ~$1.10–1.50/hr | $200/month |

Both environments use preemptible instances and auto-shutdown on GPU idle.

## Prerequisites

- [Terraform >= 1.6](https://developer.hashicorp.com/terraform/install)
- [Google Cloud SDK (`gcloud`)](https://cloud.google.com/sdk/docs/install)
- A GCP project with billing enabled
- A GCP billing account ID

## One-Time Bootstrap Steps

### 1. Authenticate

```bash
gcloud auth login
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
```

### 2. Enable required GCP APIs

```bash
gcloud services enable compute.googleapis.com \
  secretmanager.googleapis.com \
  billingbudgets.googleapis.com \
  monitoring.googleapis.com \
  storage.googleapis.com
```

### 3. Create the Terraform state bucket (manual — must exist before `terraform init`)

```bash
gcloud storage buckets create gs://YOUR_PROJECT_ID-tfstate \
  --location=us-central1 \
  --uniform-bucket-level-access
```

### 4. Request GPU quotas

GCP does **not** automatically grant GPU access. Request these in the GCP Console under **IAM & Admin → Quotas**:

- `PREEMPTIBLE_NVIDIA_T4_GPUS` in `us-central1` — usually approved automatically
- `PREEMPTIBLE_NVIDIA_A100_GPUS` in `us-central1` — requires manual request, allow 1–2 business days

### 5. Store your Kaggle credentials in Secret Manager

```bash
# First time — create the secret
gcloud secrets create kaggle-api-credentials --replication-policy="automatic"

# Add your kaggle.json (found at ~/.config/kaggle/kaggle.json or ~/.kaggle/kaggle.json)
gcloud secrets versions add kaggle-api-credentials \
  --data-file="$HOME/.config/kaggle/kaggle.json"
```

### 6. Configure your environment

```bash
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
# Edit environments/dev/terraform.tfvars with your values

cp environments/training/terraform.tfvars.example environments/training/terraform.tfvars
# Edit environments/training/terraform.tfvars with your values
```

### 7. Initialize Terraform

```bash
cd environments/dev && terraform init
cd ../training && terraform init
```

## Daily Workflow

### Start a dev session

```bash
./scripts/launch-dev.sh
```

This runs `terraform apply` and prints the SSH command. The instance auto-shuts down after 30 minutes of GPU idle time.

### Start a training run

```bash
./scripts/launch-training.sh
```

Auto-shuts down after 2 hours of GPU idle time.

### End a session manually (saves money — destroys disk)

```bash
cd environments/dev && terraform destroy -var-file="terraform.tfvars"
```

> **Important:** Always destroy rather than just stopping the instance. Stopped instances still pay for attached persistent disk. Your datasets and models are safe in GCS.

### Destroy everything

```bash
./scripts/destroy-all.sh
```

## Data Persistence

- Datasets and model checkpoints live in GCS at `gs://YOUR_PROJECT-ml-data/`
- The boot disk is ephemeral — destroyed with the instance
- The startup script mounts GCS at `/mnt/gcs-ml` on every boot
- Kaggle datasets are cached in GCS; re-launching won't re-download them

## Directory Structure

```
.
├── modules/
│   ├── gpu-instance/    # Reusable preemptible GPU instance
│   ├── storage/         # GCS bucket with lifecycle rules
│   └── budget/          # GCP billing budget + email alerts
├── environments/
│   ├── dev/             # T4, quick sessions, $50/month budget
│   └── training/        # A100, long runs, $200/month budget
└── scripts/             # Convenience wrappers
```

## Updating Kaggle Credentials

```bash
gcloud secrets versions add kaggle-api-credentials \
  --data-file="$HOME/.config/kaggle/kaggle.json"
```

## Troubleshooting

**`terraform apply` fails with quota error:**
Request the appropriate GPU quota in GCP Console → IAM & Admin → Quotas.

**Instance starts but Kaggle download fails:**
Check the startup log: `gcloud compute ssh INSTANCE_NAME --command='cat /var/log/ml-startup.log'`

**Unexpected charges:**
Check for running instances: `gcloud compute instances list`
Check for orphaned disks: `gcloud compute disks list`
