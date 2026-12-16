variable "name_prefix" {
  type = string
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "alb_arn_suffix" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "rds_identifier" {
  type    = string
  default = null
}

variable "alert_email" {
  type    = string
  default = null
}

variable "alb_5xx_threshold" {
  type    = number
  default = 10
}

variable "alb_p95_latency_threshold" {
  type    = number
  default = 2.0
}

variable "tags" {
  type    = map(string)
  default = {}
}
