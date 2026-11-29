terraform {
  required_version = ">= 1.5"

  required_providers {
    healthchecks = {
      source  = "ehsanmsb/healthchecks"
      version = ">= 1.1.0, < 2.0.0"
    }
  }
}

provider "healthchecks" {
  api_key = var.healthchecks_api_key
}

variable "healthchecks_api_key" {
  type      = string
  sensitive = true
}

variable "healthchecks_project_id" {
  type = string
}

variable "healthchecks_email_channel_id" {
  type = string
}

data "healthchecks_integration" "email" {
  project_id = var.healthchecks_project_id
  id         = var.healthchecks_email_channel_id
  type       = "email"
}

resource "healthchecks_check" "parkspot_backup" {
  project_id      = var.healthchecks_project_id
  project_api_key = var.healthchecks_api_key
  name            = "parkspot-backend: daily backup"
  slug            = "parkspot-backend-daily-backup"
  timeout         = 86400
  grace           = 14400
  tz              = "UTC"
  tags            = ["parkspot-backend"]
  channels        = [data.healthchecks_integration.email.id]
}
