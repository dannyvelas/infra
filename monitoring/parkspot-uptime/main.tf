terraform {
  required_version = ">= 1.5"

  required_providers {
    uptimerobot = {
      source  = "uptimerobot/uptimerobot"
      version = ">= 1.11.0, < 2.0.0"
    }
  }
}

# this reads the api key from UPTIMEROBOT_API_KEY
provider "uptimerobot" {}

# set via TF_VAR_alert_email - third-party integrations (Slack, etc.) are a
# paid-plan feature on UptimeRobot; email alert contacts are free
variable "alert_email" {
  type        = string
  description = "Email address to notify when the monitor goes down."
  sensitive   = true
}

# this is deliberately independent of parkspot-backend's own Grafana/Prometheus
# stack: both of those run as accessories on the same VPS as the app, so if
# the whole VPS goes down, they go down with it and can't alert on it.
# UptimeRobot polls the public endpoint from outside that failure domain.
resource "uptimerobot_alert_contact" "email" {
  name                    = "parkspot-backend alerts"
  type                    = "email"
  value                   = var.alert_email
  notification_events     = "up_and_down"
  ssl_expiration_reminder = true
}

resource "uptimerobot_monitor" "parkspot_backend_up" {
  name     = "parkspot-backend: /up"
  type     = "HTTP"
  url      = "https://api.park-spot.co/up"
  interval = 300 # free plan's fixed interval
  timeout  = 30

  success_http_response_codes = ["200"]
  ssl_expiration_reminder     = true
  follow_redirections         = true

  assigned_alert_contacts = [
    {
      alert_contact_id = uptimerobot_alert_contact.email.id
      threshold        = 0 # alert on the first failed check
      recurrence       = 0 # don't repeat the notification while still down
    }
  ]

  tags = ["parkspot-backend"]
}

# custom_settings.page mirrors the styling already live on this status page
# (confirmed via `terraform plan` after import) so applying this doesn't wipe
# it back to the API's bare default
resource "uptimerobot_psp" "parkspot_status" {
  name        = "parkspot-backend status"
  monitor_ids = [uptimerobot_monitor.parkspot_backend_up.id]

  custom_settings = {
    page = {
      theme               = "light"
      layout              = "logo_on_left"
      density             = "normal"
      show_monitor_groups = false
    }
  }
}
