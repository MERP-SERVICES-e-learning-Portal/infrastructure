variable "name_prefix" {
  type = string
}

variable "alb_dns_name" {
  type = string
}

variable "alb_https_enabled" {
  type    = bool
  default = false
}

variable "cors_allowed_origins" {
  type    = list(string)
  default = ["*"]
}

variable "price_class" {
  type    = string
  default = "PriceClass_100"
}

variable "force_destroy" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
