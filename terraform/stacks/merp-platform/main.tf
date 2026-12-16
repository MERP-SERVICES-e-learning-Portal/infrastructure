locals {
  name_prefix = "${var.project_name}-${var.environment}"
  tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

module "networking" {
  source = "../../modules/networking"

  name_prefix              = local.name_prefix
  vpc_cidr                 = var.vpc_cidr
  az_count                 = var.az_count
  single_nat_gateway       = var.single_nat_gateway
  enable_flow_logs         = var.enable_flow_logs
  flow_logs_retention_days = var.log_retention_days
  tags                     = local.tags
}

module "security" {
  source = "../../modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.networking.vpc_id
  vpc_cidr    = var.vpc_cidr
  enable_waf  = var.enable_waf
  tags        = local.tags
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = local.name_prefix
  repositories = ["merp-web", "merp-api"]
  tags         = local.tags
}

module "ecs_cluster" {
  source = "../../modules/ecs-cluster"

  name_prefix                = local.name_prefix
  vpc_id                     = module.networking.vpc_id
  kms_key_arn                = module.security.kms_key_arn
  public_subnet_ids          = module.networking.public_subnet_ids
  alb_security_group_id      = module.security.alb_security_group_id
  enable_container_insights  = true
  fargate_base_count         = var.fargate_base_count
  fargate_weight             = var.fargate_weight
  fargate_spot_weight        = var.fargate_spot_weight
  enable_deletion_protection = var.enable_deletion_protection
  acm_certificate_arn        = var.acm_certificate_arn
  waf_acl_arn                = module.security.waf_acl_arn
  tags                       = local.tags
}

module "rds" {
  source = "../../modules/rds"

  name_prefix             = local.name_prefix
  private_data_subnet_ids = module.networking.private_data_subnet_ids
  rds_security_group_id   = module.security.rds_security_group_id
  kms_key_arn             = module.security.kms_key_arn
  instance_class          = var.rds_instance_class
  allocated_storage       = var.rds_allocated_storage
  max_allocated_storage   = var.rds_max_allocated_storage
  multi_az                = var.rds_multi_az
  backup_retention_period = var.rds_backup_retention_days
  deletion_protection     = var.enable_deletion_protection
  skip_final_snapshot     = !var.enable_deletion_protection
  tags                    = local.tags
}

module "redis" {
  source = "../../modules/redis"

  name_prefix             = local.name_prefix
  private_data_subnet_ids = module.networking.private_data_subnet_ids
  redis_security_group_id = module.security.redis_security_group_id
  kms_key_arn             = module.security.kms_key_arn
  node_type               = var.redis_node_type
  num_cache_clusters      = var.redis_num_clusters
  tags                    = local.tags
}

module "cdn_storage" {
  source = "../../modules/cdn-storage"

  name_prefix       = local.name_prefix
  alb_dns_name      = module.ecs_cluster.alb_dns_name
  alb_https_enabled = var.acm_certificate_arn != null
  force_destroy     = !var.enable_deletion_protection
  tags              = local.tags
}

locals {
  active_listener_arn = coalesce(module.ecs_cluster.https_listener_arn, module.ecs_cluster.http_listener_arn)
  web_image           = var.web_image_tag != "" ? "${module.ecr.repository_urls["merp-web"]}:${var.web_image_tag}" : "public.ecr.aws/docker/library/node:20-alpine"
  api_image           = var.api_image_tag != "" ? "${module.ecr.repository_urls["merp-api"]}:${var.api_image_tag}" : "public.ecr.aws/docker/library/node:20-alpine"
  internal_api_url    = "http://merp-api.${module.ecs_cluster.service_discovery_namespace_name}:4000"
}

module "merp_api" {
  source = "../../modules/ecs-service"

  name_prefix                    = local.name_prefix
  service_name                   = "merp-api"
  aws_region                     = var.aws_region
  vpc_id                         = module.networking.vpc_id
  cluster_id                     = module.ecs_cluster.cluster_id
  cluster_name                   = module.ecs_cluster.cluster_name
  execution_role_arn             = module.ecs_cluster.ecs_execution_role_arn
  private_subnet_ids             = module.networking.private_app_subnet_ids
  ecs_security_group_id          = module.security.ecs_security_group_id
  listener_arn                   = local.active_listener_arn
  listener_priority              = 50
  path_patterns                  = ["/api/v1/*", "/api/v1"]
  container_image                = local.api_image
  container_port                 = 4000
  cpu                            = var.api_cpu
  memory                         = var.api_memory
  desired_count                  = var.api_desired_count
  min_capacity                   = var.api_min_capacity
  max_capacity                   = var.api_max_capacity
  health_check_path              = "/api/v1/health"
  s3_bucket_arns                 = [module.cdn_storage.media_bucket_arn]
  log_retention_days             = var.log_retention_days
  kms_key_arn                    = module.security.kms_key_arn
  service_discovery_namespace_id = module.ecs_cluster.service_discovery_namespace_id

  environment_variables = {
    NODE_ENV          = "production"
    PORT              = "4000"
    MEDIA_BUCKET_NAME = module.cdn_storage.media_bucket_name
    CDN_URL           = "https://${module.cdn_storage.cloudfront_domain_name}"
  }

  secrets = {
    DATABASE_URL = module.rds.database_url_secret_arn
    REDIS_URL    = module.redis.redis_url_secret_arn
  }

  tags = local.tags
}

module "merp_web" {
  source = "../../modules/ecs-service"

  name_prefix                    = local.name_prefix
  service_name                   = "merp-web"
  aws_region                     = var.aws_region
  vpc_id                         = module.networking.vpc_id
  cluster_id                     = module.ecs_cluster.cluster_id
  cluster_name                   = module.ecs_cluster.cluster_name
  execution_role_arn             = module.ecs_cluster.ecs_execution_role_arn
  private_subnet_ids             = module.networking.private_app_subnet_ids
  ecs_security_group_id          = module.security.ecs_security_group_id
  listener_arn                   = local.active_listener_arn
  listener_priority              = 100
  path_patterns                  = ["/*"]
  container_image                = local.web_image
  container_port                 = 3000
  cpu                            = var.web_cpu
  memory                         = var.web_memory
  desired_count                  = var.web_desired_count
  min_capacity                   = var.web_min_capacity
  max_capacity                   = var.web_max_capacity
  health_check_path              = "/api/health"
  s3_bucket_arns                 = [module.cdn_storage.media_bucket_arn]
  log_retention_days             = var.log_retention_days
  kms_key_arn                    = module.security.kms_key_arn
  service_discovery_namespace_id = module.ecs_cluster.service_discovery_namespace_id

  environment_variables = {
    NODE_ENV            = "production"
    PORT                = "3000"
    NEXT_PUBLIC_CDN_URL = "https://${module.cdn_storage.cloudfront_domain_name}"
    INTERNAL_API_URL    = local.internal_api_url
    MEDIA_BUCKET_NAME   = module.cdn_storage.media_bucket_name
  }

  secrets = {
    DATABASE_URL = module.rds.database_url_secret_arn
    REDIS_URL    = module.redis.redis_url_secret_arn
  }

  tags = local.tags
}

module "observability" {
  source = "../../modules/observability"

  name_prefix      = local.name_prefix
  aws_region       = var.aws_region
  alb_arn_suffix   = module.ecs_cluster.alb_arn_suffix
  ecs_cluster_name = module.ecs_cluster.cluster_name
  rds_identifier   = module.rds.identifier
  alert_email      = var.alert_email
  tags             = local.tags
}
