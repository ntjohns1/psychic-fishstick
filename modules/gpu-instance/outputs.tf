output "instance_name" {
  description = "GCP instance name"
  value       = google_compute_instance.ml_instance.name
}

output "external_ip" {
  description = "External IP address (changes on each apply)"
  value       = google_compute_instance.ml_instance.network_interface[0].access_config[0].nat_ip
}

output "service_account_email" {
  description = "Service account email attached to the instance"
  value       = google_service_account.ml_instance_sa.email
}

output "self_link" {
  description = "GCP instance self link"
  value       = google_compute_instance.ml_instance.self_link
}

output "zone" {
  description = "Zone where the instance is deployed"
  value       = google_compute_instance.ml_instance.zone
}
