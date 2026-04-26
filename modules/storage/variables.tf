variable "bucket_name" {
  description = "Globally unique GCS bucket name"
  type        = string
}

variable "location" {
  description = "GCS bucket location — should match compute region to avoid transfer fees"
  type        = string
  default     = "US-CENTRAL1"
}

variable "dataset_retention_days" {
  description = "Delete objects under datasets/ after this many days"
  type        = number
  default     = 90
}

variable "model_archive_days" {
  description = "Move objects under models/ to Nearline storage after this many days"
  type        = number
  default     = 30
}

variable "model_delete_days" {
  description = "Delete objects under models/ after this many days (from creation)"
  type        = number
  default     = 365
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete bucket even when non-empty"
  type        = bool
  default     = false
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}
