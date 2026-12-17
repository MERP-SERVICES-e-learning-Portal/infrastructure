variable "account_id" {
  description = "Cloudflare Account ID"
  type        = string
}

variable "zone_id" {
  description = "Cloudflare Zone ID for the domain"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource naming"
  type        = string
}

variable "web_hostname" {
  description = "FQDN for MERP Web (e.g. app.merp-services.com)"
  type        = string
}

variable "api_hostname" {
  description = "FQDN for MERP API (e.g. api.merp-services.com)"
  type        = string
}

variable "admin_hostname" {
  description = "FQDN for MERP Admin Portal (e.g. admin.merp-services.com)"
  type        = string
}

variable "origin_ips" {
  description = "List of public IPv4 addresses of Contabo k3s ingress nodes"
  type        = list(string)
}

variable "alert_email" {
  description = "Email for Cloudflare Load Balancer origin health alerts"
  type        = string
  default     = null
}
