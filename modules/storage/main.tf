resource "google_storage_bucket" "ml_bucket" {
  name          = var.bucket_name
  location      = var.location
  project       = var.project_id
  storage_class = "STANDARD"
  force_destroy = var.force_destroy

  uniform_bucket_level_access = true

  lifecycle_rule {
    condition {
      age            = var.dataset_retention_days
      matches_prefix = ["datasets/"]
    }
    action { type = "Delete" }
  }

  lifecycle_rule {
    condition {
      age            = var.model_archive_days
      matches_prefix = ["models/"]
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  # Delete from Nearline after the full retention period elapses
  lifecycle_rule {
    condition {
      age            = var.model_delete_days
      matches_prefix = ["models/"]
    }
    action { type = "Delete" }
  }
}

# Seed the logical folder structure with zero-byte placeholder objects
resource "google_storage_bucket_object" "folders" {
  for_each = toset([
    "datasets/",
    "models/checkpoints/",
    "models/exports/",
    "notebooks/",
    "scripts/",
  ])

  name    = each.key
  content = " "
  bucket  = google_storage_bucket.ml_bucket.name
}
