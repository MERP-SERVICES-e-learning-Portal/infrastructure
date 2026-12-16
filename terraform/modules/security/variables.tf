variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block for ALB egress scoping"
  type        = string
}

variable "enable_waf" {
  description = "Attach AWS WAFv2 to ALB"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
