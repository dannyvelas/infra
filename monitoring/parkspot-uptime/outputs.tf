output "monitor_id" {
  value = uptimerobot_monitor.parkspot_backend_up.id
}

output "alert_contact_id" {
  value = uptimerobot_alert_contact.email.id
}

output "status_page_id" {
  value = uptimerobot_psp.parkspot_status.id
}

output "status_page_url_key" {
  value = uptimerobot_psp.parkspot_status.url_key
}
