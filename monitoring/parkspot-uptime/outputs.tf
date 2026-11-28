output "monitor_id" {
  value = uptimerobot_monitor.parkspot_backend_up.id
}

output "integration_id" {
  value = uptimerobot_integration.slack.id
}
