output "budget_name" {
  description = "GCP billing budget resource name"
  value       = google_billing_budget.ml_budget.name
}

output "notification_channel_name" {
  description = "Cloud Monitoring notification channel name"
  value       = google_monitoring_notification_channel.email.name
}
