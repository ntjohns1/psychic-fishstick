variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "billing_account_id" {
  description = "GCP billing account ID (format: XXXXXX-XXXXXX-XXXXXX)"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone — us-central1-b often has better A100 availability than -a"
  type        = string
  default     = "us-central1-b"
}

variable "instance_name" {
  description = "Instance name"
  type        = string
  default     = "ml-training"
}

variable "machine_type" {
  description = "GCP machine type — A100 requires a2-highgpu-1g, not n1-standard-*"
  type        = string
  default     = "a2-highgpu-1g"
}

variable "gpu_type" {
  description = "GPU accelerator type"
  type        = string
  default     = "nvidia-tesla-a100"
}

variable "gpu_count" {
  description = "Number of GPUs"
  type        = number
  default     = 1
}

variable "disk_size_gb" {
  description = "Boot disk size in GB — larger for training datasets"
  type        = number
  default     = 200
}

variable "preemptible" {
  description = "Use preemptible instance"
  type        = bool
  default     = true
}

variable "auto_shutdown_minutes" {
  description = "Minutes of GPU idle before auto-shutdown"
  type        = number
  default     = 120
}

variable "monthly_budget_usd" {
  description = "Monthly spend target in USD"
  type        = number
  default     = 200
}

variable "alert_email" {
  description = "Email for budget alerts"
  type        = string
}

variable "bucket_name" {
  description = "GCS bucket name — shared with dev environment"
  type        = string
}

variable "ssh_user" {
  description = "Linux username for SSH"
  type        = string
  default     = "mluser"
}

variable "ssh_public_key" {
  description = "SSH public key content"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH — use your home IP (x.x.x.x/32)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "startup_script_extra" {
  description = "Extra shell commands to run at instance startup"
  type        = string
  default     = ""
}

variable "kaggle_secret_name" {
  description = "Secret Manager secret name holding kaggle.json"
  type        = string
  default     = "kaggle-api-credentials"
}
