terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.40"
    }
  }
}

# Enforce Strict TLS, HTTP/3, and modern security posture on the zone
resource "cloudflare_zone_settings_override" "this" {
  zone_id = var.zone_id

  settings {
    ssl                      = "strict"
    always_use_https         = "on"
    min_tls_version          = "1.2"
    tls_1_3                  = "on"
    automatic_https_rewrites = "on"
    http3                    = "on"
    brotli                   = "on"
    zero_rtt                 = "on"
    security_level           = "high"
  }
}

# Health monitor for Contabo k3s Ingress nodes
resource "cloudflare_load_balancer_monitor" "ingress" {
  account_id     = var.account_id
  type           = "https"
  expected_codes = "200"
  method         = "GET"
  path           = "/api/health"
  interval       = 30
  timeout        = 5
  retries        = 2
  port           = 443
  description    = "${var.name_prefix} k3s Ingress health check"

  header {
    header = "Host"
    values = [var.web_hostname]
  }
}

# Origin Pool across all Contabo ingress nodes for automatic failover
resource "cloudflare_load_balancer_pool" "contabo" {
  account_id = var.account_id
  name       = "${var.name_prefix}-contabo-pool"
  monitor    = cloudflare_load_balancer_monitor.ingress.id
  minimum_origins = 1

  dynamic "origins" {
    for_each = { for idx, ip in var.origin_ips : idx => ip }
    content {
      name    = "contabo-node-${origins.key}"
      address = origins.value
      enabled = true
      weight  = 1
    }
  }

  notification_email = var.alert_email
}

# Load Balancer for Web & API
resource "cloudflare_load_balancer" "web" {
  zone_id          = var.zone_id
  name             = var.web_hostname
  fallback_pool_id = cloudflare_load_balancer_pool.contabo.id
  default_pool_ids = [cloudflare_load_balancer_pool.contabo.id]
  proxied          = true
  steering_policy  = "random"
  session_affinity = "none"
}

resource "cloudflare_load_balancer" "api" {
  zone_id          = var.zone_id
  name             = var.api_hostname
  fallback_pool_id = cloudflare_load_balancer_pool.contabo.id
  default_pool_ids = [cloudflare_load_balancer_pool.contabo.id]
  proxied          = true
  steering_policy  = "random"
  session_affinity = "none"
}

resource "cloudflare_load_balancer" "admin" {
  zone_id          = var.zone_id
  name             = var.admin_hostname
  fallback_pool_id = cloudflare_load_balancer_pool.contabo.id
  default_pool_ids = [cloudflare_load_balancer_pool.contabo.id]
  proxied          = true
  steering_policy  = "random"
  session_affinity = "none"
}

# Rate limiting: protect auth endpoints & API from brute force / abuse
resource "cloudflare_ruleset" "rate_limiting" {
  zone_id     = var.zone_id
  name        = "${var.name_prefix} API Rate Limiting"
  description = "Protect auth and API endpoints at the edge"
  kind        = "zone"
  phase       = "http_ratelimit"

  rules {
    action = "block"
    ratelimit {
      characteristics     = ["cf.colo.id", "ip.src"]
      period              = 60
      requests_per_period = 20
      mitigation_timeout  = 60
    }
    expression  = "(http.request.uri.path contains \"/api/v1/auth/\")"
    description = "Strict rate limit on authentication endpoints (20 req/min/IP)"
    enabled     = true
  }

  rules {
    action = "block"
    ratelimit {
      characteristics     = ["cf.colo.id", "ip.src"]
      period              = 60
      requests_per_period = 300
      mitigation_timeout  = 60
    }
    expression  = "(http.request.uri.path starts_with \"/api/\")"
    description = "General API rate limit (300 req/min/IP)"
    enabled     = true
  }
}

# Edge Cache Rules: cache static assets aggressively, bypass API
resource "cloudflare_ruleset" "cache_rules" {
  zone_id     = var.zone_id
  name        = "${var.name_prefix} Edge Cache Rules"
  description = "Cache static Next.js assets & bypass dynamic API routes"
  kind        = "zone"
  phase       = "http_request_cache_settings"

  rules {
    action = "set_cache_settings"
    action_parameters {
      cache = true
      edge_ttl {
        mode    = "override_origin"
        default = 2592000 # 30 days
      }
      browser_ttl {
        mode    = "override_origin"
        default = 86400
      }
    }
    expression  = "(http.request.uri.path starts_with \"/_next/static/\")"
    description = "Cache immutable Next.js static bundles at edge"
    enabled     = true
  }

  rules {
    action = "set_cache_settings"
    action_parameters {
      cache = false
    }
    expression  = "(http.request.uri.path starts_with \"/api/\")"
    description = "Never cache API responses at edge"
    enabled     = true
  }
}
