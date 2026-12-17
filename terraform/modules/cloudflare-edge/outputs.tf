output "web_lb_hostname" {
  value = cloudflare_load_balancer.web.name
}

output "api_lb_hostname" {
  value = cloudflare_load_balancer.api.name
}

output "pool_id" {
  value = cloudflare_load_balancer_pool.contabo.id
}
