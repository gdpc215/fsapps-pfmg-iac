/*
 * DEVELOPMENT ENVIRONMENT CONFIGURATION
 * ===================================
 * Main entry point for the Eatsy development environment deployment.
 */

#################################################
# MODULE CONFIGURATION
#################################################
locals {
  api_function_prefix             = "api-dev"
  gmail_connector_function_prefix = "gmail-connect-dev"
  swa_prefix                      = "app-dev"
}

module "azure" {
  source = "../../modules/azure"

  app_code              = var.app_code
  environment           = var.environment
  location              = var.location
  location_short        = var.location_short
  vnet_address_space    = local.vnet_address_space
  backend_subnet_prefix = local.backend_subnet_prefix
  dev_ip_address        = var.dev_ip_address

  # Secrets
  domain_name          = local.domain_name
  github_user          = local.github_user
  github_pat_token     = local.github_pat_token
  sql_user             = local.sql_user
  sql_pass             = local.sql_pass
  cloudflare_zone_id   = local.cloudflare_zone_id
  cloudflare_api_token = local.cloudflare_api_token

  # Integrations
  # supabase_url                 = local.supabase_url
  # supabase_key                 = local.supabase_key

  providers = {
    azurerm = azurerm
    azapi   = azapi
    azuread = azuread
  }
}

module "cf" {
  source = "../../modules/integrations/cloudflare"

  environment = var.environment
  app_code    = var.app_code

  zone_id = local.cloudflare_zone_id

  # API Function App
  api_function_subdomain      = local.api_function_prefix
  api_function_target         = module.azure.function_app_default_hostname # container_app_base_fqdn
  api_function_txt_value      = module.azure.function_app_custom_domain_verification_id
  api_function_component_name = module.azure.function_app_name

  # Gmail Connector Function App
  gmail_connector_function_subdomain      = local.gmail_connector_function_prefix
  gmail_connector_function_target         = module.azure.function_app_default_hostname # container_app_base_fqdn
  gmail_connector_function_txt_value      = module.azure.function_app_custom_domain_verification_id
  gmail_connector_function_component_name = module.azure.function_app_name

  # Static Web App (General Site)
  swa_app_subdomain      = local.swa_prefix
  swa_app_target         = module.azure.general_site_default_host
  swa_app_component_name = module.azure.general_site_component_name

  # Apex/root -> Static Web App
  apex_subdomain = "@"
  root_target    = module.azure.general_site_default_host

  proxy_enabled = var.cloudflare_dns_proxy_enabled
}

module "gh" {
  source = "../../modules/integrations/github"

  environment = var.environment
  app_code    = var.app_code

  github_user      = local.github_user
  github_pat_token = local.github_pat_token

  tenant_id       = module.azure.tenant_id
  subscription_id = module.azure.subscription_id
  sp_client_id    = module.azure.service_principal_client_id
  sp_principal_id = module.azure.service_principal_object_id

  swa_deploy_business_general = module.azure.general_site_deploy_token

  api_url = "${local.api_function_prefix}.${var.app_code}.${local.domain_name}"
}
