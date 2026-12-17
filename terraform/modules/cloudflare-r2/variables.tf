variable "account_id" {
  description = "Cloudflare Account ID"
  type        = string
}

variable "name_prefix" {
  description = "Bucket naming prefix (e.g. merp-prod)"
  type        = string
}

variable "location_hint" {
  description = "R2 jurisdiction/location hint (WNAM, ENAM, WEUR, EEUR, APAC)"
  type        = string
  default     = "WEUR"
}

variable "create_state_bucket" {
  description = "Whether to provision an R2 bucket for Terraform remote state"
  type        = bool
  default     = false
}
