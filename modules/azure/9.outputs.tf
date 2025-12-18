/*
 * OUTPUTS CONFIGURATION - CORE MODULE
 * ===============================
 * This file defines the output values provided by the core infrastructure module.
 */

#################################################
# OUTPUTS REQUIRED BY THE DOMAIN MODULE
#################################################
output "tenant_id" {
  value       = data.azuread_client_config.current.tenant_id
  description = "Tenant ID"
} 
output "subscription_id" {
  value       = data.azurerm_subscription.current.subscription_id
  description = "Subscription ID"
}  
output "resource_group" {
  value = azurerm_resource_group.main_rg.name
  description = "Resource Group name"
}
output "service_principal_client_id" {
  value       = azuread_application.svpr01.client_id
  description = "The Client ID for the Service Principal"
}
output "service_principal_object_id" {
  value       = azuread_service_principal.svpr01_sp.object_id
  description = "The Object ID of the Service Principal"
}
output "service_principal_client_secret" {
  value       = azuread_application_password.svpr01_client_secret.value
  description = "The Client Secret for the Service Principal"
  sensitive   = true
}

#################################################
# STATIC WEB APP OUTPUTS
#################################################
output "general_site_default_host" {
  description = "Default host of the Site"
  value       = azurerm_static_web_app.general_site.default_host_name
}
output "general_site_component_name" {
  description = "Component name of the Site"
  value       = azurerm_static_web_app.general_site.name
}
output "general_site_deploy_token" {
  description = "Deployment token for the Site"
  value       = azurerm_static_web_app.general_site.api_key
  sensitive   = true
}

#################################################
# FUNCTION APP OUTPUTS
#################################################
output "function_app_name" {
  description = "Name of the Function App"
  value       = azurerm_linux_function_app.function_app.name
}

output "function_app_default_hostname" {
  description = "Default hostname of the Function App"
  value       = azurerm_linux_function_app.function_app.default_hostname
}

output "function_app_id" {
  description = "Resource ID of the Function App"
  value       = azurerm_linux_function_app.function_app.id
}

output "function_app_principal_id" {
  description = "Principal ID of the Function App managed identity"
  value       = azurerm_linux_function_app.function_app.identity[0].principal_id
  sensitive   = true
}

output "function_app_custom_domain_verification_id" {
  value       = azurerm_linux_function_app.function_app.custom_domain_verification_id
  description = "Use as TXT value if Azure requests domain ownership verification for Function Apps"
  sensitive   = true
}

#################################################
# SQL DATABASE OUTPUTS
#################################################
output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL Server"
  value       = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Name of the SQL Database"
  value       = azurerm_mssql_database.sql_db.name
}

#################################################
# STORAGE ACCOUNT OUTPUTS
#################################################
output "storage_account_name" {
  description = "Name of the main storage account"
  value       = azurerm_storage_account.storage_account.name
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.storage_account.primary_blob_endpoint
}

output "storage_container_name" {
  description = "Name of the storage container"
  value       = azapi_resource.container.name
}