output "instance_external_ip" {
  description = "External IP of the ML training instance"
  value       = module.gpu_instance.external_ip
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh ${var.ssh_user}@${module.gpu_instance.external_ip}"
}

output "startup_log_command" {
  description = "Command to tail the startup log"
  value       = "gcloud compute ssh ${var.instance_name} --zone=${var.zone} --command='tail -f /var/log/ml-startup.log'"
}

output "bucket_url" {
  description = "GCS bucket URL"
  value       = module.storage.bucket_url
}

output "instance_name" {
  description = "Instance name"
  value       = module.gpu_instance.instance_name
}
