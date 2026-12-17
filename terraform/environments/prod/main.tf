terraform {
  required_version = ">= 1.6.0"

  backend "s3" {}

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.40"
    }
  }
}

provider "cloudflare" {}

variable "cloudflare_account_id" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}

variable "origin_ips" {
  type = list(string)
}

variable "alert_email" {
  type    = string
  default = null
}

module "r2" {
  source = "../../modules/cloudflare-r2"

  account_id          = var.cloudflare_account_id
  name_prefix         = "merp-prod"
  create_state_bucket = true
}

module "edge" {
  source = "../../modules/cloudflare-edge"

  account_id   = var.cloudflare_account_id
  zone_id      = var.cloudflare_zone_id
  name_prefix  = "merp-prod"
  web_hostname   = "app.merp-services.com"
  api_hostname   = "api.merp-services.com"
  admin_hostname = "admin.merp-services.com"
  origin_ips   = var.origin_ips
  alert_email  = var.alert_email
}

output "r2_media_bucket" {
  value = module.r2.media_bucket_name
}

output "r2_backups_bucket" {
  value = module.r2.backups_bucket_name
}

output "r2_endpoint" {
  value = module.r2.r2_s3_endpoint
}
