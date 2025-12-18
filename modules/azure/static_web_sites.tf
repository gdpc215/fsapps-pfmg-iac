/*
 * FRONT SITES 
 * ==========================================
 * This file contains the DNS configuration and custom domains for Static Web Apps
 * in the Eatsy platform. These resources are part of the first deployment phase.
 */

# Site
resource "azurerm_static_web_app" "general_site" {
  name                = "ASTW01${local.suffix_upper}"
  resource_group_name = azurerm_resource_group.main_rg.name
  location            = var.location
  tags                = local.common_tags

  app_settings = {
    # SUPABASE_URL      = var.supabase_url
    # SUPABASE_ANON_KEY = var.supabase_key
  }
}

#################################################
# CUSTOM DOMAINS (Apex must use TXT validation; subdomains use CNAME)
#################################################

# App
resource "azurerm_static_web_app_custom_domain" "business_root" {
  static_web_app_id = azurerm_static_web_app.general_site.id
  domain_name       = "app.${var.app_code}.${var.domain_name}"
  validation_type   = "cname-delegation"
}

# Compute allowed origins for API CORS
locals {
  api_allowed_origins = [
    "https://${azurerm_static_web_app.general_site.default_host_name}",
    "https://app.${var.app_code}.${var.domain_name}",
    "https://${var.app_code}.${var.domain_name}"
  ]
}
