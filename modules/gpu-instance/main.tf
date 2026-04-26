locals {
  startup_script = templatefile("${path.module}/scripts/startup.sh", {
    ssh_user             = var.ssh_user
    project_id           = var.project_id
    kaggle_secret_name   = var.kaggle_secret_name
    gcs_bucket_name      = var.gcs_bucket_name
    auto_shutdown_minutes = var.auto_shutdown_minutes
    startup_script_extra = var.startup_script_extra
  })
}

resource "google_service_account" "ml_instance_sa" {
  project      = var.project_id
  account_id   = "${var.instance_name}-sa"
  display_name = "ML Instance SA — ${var.instance_name}"
}

resource "google_secret_manager_secret_iam_member" "kaggle_secret_access" {
  project   = var.project_id
  secret_id = var.kaggle_secret_name
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.ml_instance_sa.email}"
}

resource "google_storage_bucket_iam_member" "bucket_access" {
  bucket = var.gcs_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.ml_instance_sa.email}"
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "${var.instance_name}-allow-ssh"
  network = "default"
  project = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [var.allowed_ssh_cidr]
  target_tags   = ["ml-instance"]
}

resource "google_compute_instance" "ml_instance" {
  name         = var.instance_name
  machine_type = var.machine_type
  zone         = var.zone
  project      = var.project_id

  # All three fields required for preemptible GPU instances
  scheduling {
    preemptible        = var.preemptible
    automatic_restart  = false
    on_host_maintenance = "TERMINATE"
  }

  guest_accelerator {
    type  = var.gpu_type
    count = var.gpu_count
  }

  boot_disk {
    initialize_params {
      # Pre-built Deep Learning VM: CUDA, cuDNN, PyTorch, and NVIDIA drivers included.
      # Avoids 20–30 min driver install on every preemptible restart.
      image = "projects/deeplearning-platform-release/global/images/family/pytorch-latest-gpu"
      size  = var.disk_size_gb
      type  = var.disk_type
    }
  }

  network_interface {
    network = "default"
    access_config {}
  }

  metadata = {
    ssh-keys              = "${var.ssh_user}:${var.ssh_public_key}"
    install-nvidia-driver = "True"
    startup-script        = local.startup_script
  }

  service_account {
    email  = google_service_account.ml_instance_sa.email
    scopes = ["cloud-platform"]
  }

  tags = ["ml-instance"]

  # Prevent Terraform from rebooting the instance when only the startup script changes
  lifecycle {
    ignore_changes = [metadata["startup-script"]]
  }
}
