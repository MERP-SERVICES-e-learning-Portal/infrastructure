terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.40"
    }
  }
}

resource "cloudflare_r2_bucket" "media" {
  account_id = var.account_id
  name       = "${var.name_prefix}-media"
  location   = var.location_hint
}

resource "cloudflare_r2_bucket" "backups" {
  account_id = var.account_id
  name       = "${var.name_prefix}-backups"
  location   = var.location_hint
}

resource "cloudflare_r2_bucket" "tf_state" {
  count      = var.create_state_bucket ? 1 : 0
  account_id = var.account_id
  name       = "${var.name_prefix}-tf-state"
  location   = var.location_hint
}
