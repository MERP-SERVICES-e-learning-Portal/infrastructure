terraform {
  required_version = ">= 1.6.0"

  backend "s3" {}

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "web_image_tag" {
  type    = string
  default = ""
}

variable "acm_certificate_arn" {
  type    = string
  default = null
}

variable "alert_email" {
  type    = string
  default = null
}

module "platform" {
  source = "../../stacks/merp-platform"

  environment                = "prod"
  aws_region                 = var.aws_region
  vpc_cidr                   = "10.30.0.0/16"
  az_count                   = 2
  single_nat_gateway         = false
  enable_waf                 = true
  enable_deletion_protection = true
  acm_certificate_arn        = var.acm_certificate_arn

  fargate_base_count  = 2
  fargate_weight      = 1
  fargate_spot_weight = 0

  rds_instance_class        = "db.t4g.medium"
  rds_allocated_storage     = 50
  rds_max_allocated_storage = 500
  rds_multi_az              = true
  rds_backup_retention_days = 30

  redis_node_type    = "cache.t4g.small"
  redis_num_clusters = 2

  web_image_tag     = var.web_image_tag
  web_cpu           = 1024
  web_memory        = 2048
  web_desired_count = 2
  web_min_capacity  = 2
  web_max_capacity  = 10

  log_retention_days = 30
  alert_email        = var.alert_email
}

output "cloudfront_url" {
  value = module.platform.cloudfront_url
}

output "ecr_repositories" {
  value = module.platform.ecr_repositories
}

output "ecs_cluster_name" {
  value = module.platform.ecs_cluster_name
}

output "merp_web_service_name" {
  value = module.platform.merp_web_service_name
}
