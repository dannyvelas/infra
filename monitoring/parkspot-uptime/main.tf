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

# set via TF_VAR_slack_webhook_url - reuses the same #alerts webhook as the
# parkspot-backend Grafana alerts (see ../../../backend-parkspot/ops/grafana)
variable "slack_webhook_url" {
  type        = string
  description = "Slack incoming webhook URL for uptime alerts."
  sensitive   = true
}

# this is deliberately independent of parkspot-backend's own Grafana/Prometheus
# stack: both of those run as accessories on the same VPS as the app, so if
# the whole VPS goes down, they go down with it and can't alert on it.
# UptimeRobot polls the public endpoint from outside that failure domain.
resource "uptimerobot_integration" "slack" {
  name                     = "parkspot-backend alerts"
  type                     = "slack"
  value                    = var.slack_webhook_url
  custom_value             = "#alerts"
  enable_notifications_for = 1 # up and down
  ssl_expiration_reminder  = true
}

resource "uptimerobot_monitor" "parkspot_backend_up" {
  name     = "parkspot-backend: /up"
  type     = "HTTP"
  url      = "https://api.park-spot.co/up"
  interval = 300 # free plan's fixed interval
  timeout  = 30

  success_http_response_codes = ["200"]
  ssl_expiration_reminder     = true

  assigned_alert_contacts = [
    {
      alert_contact_id = uptimerobot_integration.slack.id
      threshold        = 0 # alert on the first failed check
      recurrence       = 0 # don't repeat the notification while still down
    }
  ]

  tags = ["parkspot-backend"]
}
