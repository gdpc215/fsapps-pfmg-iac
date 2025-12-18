
# TXT for Function App domain verification (if provided)
resource "cloudflare_dns_record" "function_asuid" {
  count   = var.function_txt_value != null ? 1 : 0
  zone_id = var.zone_id
  name    = "asuid.${var.function_subdomain}.${var.app_code}"
  type    = "TXT"
  ttl     = 1
  content = var.function_txt_value
}

# Function App CNAME
resource "cloudflare_dns_record" "function_cname" {
  zone_id = var.zone_id
  name    = "${var.function_subdomain}.${var.app_code}"
  type    = "CNAME"
  ttl     = 1
  proxied = var.proxy_enabled
  comment = var.function_component_name
  content = var.function_target
}

# Static Web App (General Site) - App subdomain
resource "cloudflare_dns_record" "swa_app" {
  zone_id = var.zone_id
  name    = "${var.swa_app_subdomain}.${var.app_code}"
  type    = "CNAME"
  ttl     = 1
  proxied = var.proxy_enabled
  comment = var.swa_app_component_name
  content = var.swa_app_target
}

# Apex CNAME -> Static Web App (uses CNAME flattening)
resource "cloudflare_dns_record" "apex" {
  zone_id = var.zone_id
  name    = "${var.apex_subdomain}.${var.app_code}"
  type    = "CNAME"
  ttl     = 1
  proxied = var.proxy_enabled
  content = var.root_target
}
