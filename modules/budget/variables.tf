variable "billing_account_id" {
  description = "GCP billing account ID (format: XXXXXX-XXXXXX-XXXXXX)"
  type        = string
  sensitive   = true
}

variable "project_id" {
  description = "GCP project ID to scope the budget to"
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly spend target in USD"
  type        = number
}

variable "alert_email" {
  description = "Email address to receive budget alert notifications"
  type        = string
}

variable "budget_display_name" {
  description = "Human-readable name for this budget"
  type        = string
  default     = "ML Compute Budget"
}
