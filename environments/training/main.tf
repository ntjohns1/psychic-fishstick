terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "REPLACE_WITH_YOUR_PROJECT_ID-tfstate"
    prefix = "ml-env/training"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Storage module is shared between environments via the same bucket_name.
# Running terraform apply in both environments is safe — the bucket already
# exists after dev apply, and Terraform will update-in-place rather than recreate.
module "storage" {
  source = "../../modules/storage"

  project_id             = var.project_id
  bucket_name            = var.bucket_name
  location               = upper(var.region)
  dataset_retention_days = 90
  model_archive_days     = 30
  model_delete_days      = 365
  force_destroy          = false
}

module "budget" {
  source = "../../modules/budget"

  billing_account_id  = var.billing_account_id
  project_id          = var.project_id
  monthly_budget_usd  = var.monthly_budget_usd
  alert_email         = var.alert_email
  budget_display_name = "ML Training Budget"
}

module "gpu_instance" {
  source = "../../modules/gpu-instance"

  project_id            = var.project_id
  zone                  = var.zone
  instance_name         = var.instance_name
  machine_type          = var.machine_type
  gpu_type              = var.gpu_type
  gpu_count             = var.gpu_count
  disk_size_gb          = var.disk_size_gb
  preemptible           = var.preemptible
  auto_shutdown_minutes = var.auto_shutdown_minutes
  kaggle_secret_name    = var.kaggle_secret_name
  gcs_bucket_name       = module.storage.bucket_name
  ssh_user              = var.ssh_user
  ssh_public_key        = var.ssh_public_key
  allowed_ssh_cidr      = var.allowed_ssh_cidr
  startup_script_extra  = var.startup_script_extra

  depends_on = [module.storage]
}
