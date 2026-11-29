output "check_id" {
  value = healthchecks_check.parkspot_backup.id
}

output "ping_url" {
  value     = healthchecks_check.parkspot_backup.ping_url
  sensitive = true
}
