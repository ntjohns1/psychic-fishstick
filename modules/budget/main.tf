resource "google_monitoring_notification_channel" "email" {
  display_name = "ML Budget Alert — ${var.alert_email}"
  type         = "email"
  project      = var.project_id

  labels = {
    email_address = var.alert_email
  }
}

resource "google_billing_budget" "ml_budget" {
  billing_account = var.billing_account_id
  display_name    = var.budget_display_name

  budget_filter {
    projects = ["projects/${var.project_id}"]

    # Scope to Compute Engine and Cloud Storage — avoids noise from unrelated GCP usage
    services = [
      "services/6F81-5844-456A", # Compute Engine
      "services/95FF-2EF5-5EA1", # Cloud Storage
    ]
  }

  amount {
    specified_amount {
      currency_code = "USD"
      units         = tostring(var.monthly_budget_usd)
    }
  }

  # Alert at 50%, 80%, 100% — using actual spend, not forecasts, to avoid false alarms
  threshold_rules {
    threshold_percent = 0.5
    spend_basis       = "CURRENT_SPEND"
  }
  threshold_rules {
    threshold_percent = 0.8
    spend_basis       = "CURRENT_SPEND"
  }
  threshold_rules {
    threshold_percent = 1.0
    spend_basis       = "CURRENT_SPEND"
  }
  # 110% catches overages from long-running jobs that crossed the month boundary
  threshold_rules {
    threshold_percent = 1.1
    spend_basis       = "CURRENT_SPEND"
  }

  all_updates_rule {
    monitoring_notification_channels = [
      google_monitoring_notification_channel.email.name,
    ]
    disable_default_iam_recipients = false
  }
}
