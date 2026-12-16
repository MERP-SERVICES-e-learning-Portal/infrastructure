output "cloudfront_url" {
  value = "https://${module.cdn_storage.cloudfront_domain_name}"
}

output "alb_dns_name" {
  value = module.ecs_cluster.alb_dns_name
}

output "ecr_repositories" {
  value = module.ecr.repository_urls
}

output "ecs_cluster_name" {
  value = module.ecs_cluster.cluster_name
}

output "merp_web_service_name" {
  value = module.merp_web.service_name
}

output "merp_api_service_name" {
  value = module.merp_api.service_name
}

output "internal_api_url" {
  value = local.internal_api_url
}

output "media_bucket_name" {
  value = module.cdn_storage.media_bucket_name
}
