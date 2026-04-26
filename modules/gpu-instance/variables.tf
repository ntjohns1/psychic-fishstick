variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "zone" {
  description = "GCP zone for the instance"
  type        = string
}

variable "instance_name" {
  description = "Unique name for this instance, e.g. ml-dev or ml-training"
  type        = string
}

variable "machine_type" {
  description = "GCP machine type. T4/V100: use n1-standard-*. A100: must use a2-highgpu-1g"
  type        = string
}

variable "gpu_type" {
  description = "GPU accelerator type (nvidia-tesla-t4, nvidia-tesla-v100, nvidia-tesla-a100)"
  type        = string
}

variable "gpu_count" {
  description = "Number of GPUs to attach"
  type        = number
  default     = 1
}

variable "disk_size_gb" {
  description = "Boot disk size in GB"
  type        = number
  default     = 100
}

variable "disk_type" {
  description = "Boot disk type: pd-ssd or pd-balanced"
  type        = string
  default     = "pd-ssd"
}

variable "preemptible" {
  description = "Use preemptible instance for 60-90% cost savings"
  type        = bool
  default     = true
}

variable "auto_shutdown_minutes" {
  description = "Minutes of GPU idle time before the instance shuts itself down"
  type        = number
  default     = 60
}

variable "kaggle_secret_name" {
  description = "Secret Manager secret name holding kaggle.json contents"
  type        = string
  default     = "kaggle-api-credentials"
}

variable "gcs_bucket_name" {
  description = "GCS bucket name to mount at /mnt/gcs-ml on the instance"
  type        = string
}

variable "ssh_user" {
  description = "Linux username for SSH access"
  type        = string
  default     = "mluser"
}

variable "ssh_public_key" {
  description = "SSH public key content (e.g. contents of ~/.ssh/id_rsa.pub)"
  type        = string
  sensitive   = true
}

variable "allowed_ssh_cidr" {
  description = "CIDR range allowed to SSH. Set to your home IP (x.x.x.x/32) for security"
  type        = string
  default     = "0.0.0.0/0"
}

variable "startup_script_extra" {
  description = "Additional shell commands appended to the startup script (e.g. Kaggle dataset downloads)"
  type        = string
  default     = ""
}
