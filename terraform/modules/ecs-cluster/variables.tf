variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "kms_key_arn" {
  type    = string
  default = null
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "enable_container_insights" {
  type    = bool
  default = true
}

variable "fargate_base_count" {
  type    = number
  default = 1
}

variable "fargate_weight" {
  type    = number
  default = 1
}

variable "fargate_spot_weight" {
  type    = number
  default = 0
}

variable "enable_deletion_protection" {
  type    = bool
  default = false
}

variable "acm_certificate_arn" {
  type    = string
  default = null
}

variable "waf_acl_arn" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
