/*
 * FUNCTION APP CONFIGURATION - CORE MODULE
 * ========================================
 * This file contains the Azure Function App configuration
 */

#################################################
# STORAGE ACCOUNT FOR FUNCTION APP
#################################################
resource "azurerm_storage_account" "function_storage" {
  name                     = "stfn01${local.suffix_lower}"
  resource_group_name      = azurerm_resource_group.main_rg.name
  location                 = azurerm_resource_group.main_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = local.common_tags
}

#################################################
# APP SERVICE PLAN (CONSUMPTION)
#################################################
resource "azurerm_service_plan" "function_plan" {
  name                = "ASP01${local.suffix_upper}"
  location            = azurerm_resource_group.main_rg.location
  resource_group_name = azurerm_resource_group.main_rg.name
  os_type             = "Linux"
  sku_name            = "Y1" # Consumption plan

  tags = local.common_tags
}

#################################################
# FUNCTION APP
#################################################
resource "azurerm_linux_function_app" "function_app" {
  name                       = "func01${local.suffix_lower}"
  location                   = azurerm_resource_group.main_rg.location
  resource_group_name        = azurerm_resource_group.main_rg.name
  service_plan_id            = azurerm_service_plan.function_plan.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key

  virtual_network_subnet_id = azurerm_subnet.backend_subnet.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      java_version = "17"
    }

    ftps_state = "FtpsOnly"

    cors {
      allowed_origins = ["*"]
    }
  }

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "java"
    "WEBSITE_RUN_FROM_PACKAGE" = "1"

    # Key Vault references
    "SQL_SERVER_FQDN"   = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/sql-server-fqdn/)"
    "SQL_DATABASE_NAME" = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/sql-database-name/)"
    "SQL_ADMIN_USER"    = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/sql-admin-user/)"
    "SQL_ADMIN_PASS"    = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/sql-admin-pass/)"

    "STORAGE_ACCOUNT_NAME"   = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/storage-account-name/)"
    "STORAGE_CONTAINER_NAME" = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/storage-container-name/)"
    "STORAGE_URL"            = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.keyvault.vault_uri}secrets/storage-url/)"
  }

  tags = local.common_tags

  depends_on = [
    azurerm_key_vault_secret.sql_server_fqdn,
    azurerm_key_vault_secret.sql_database_name,
    azurerm_key_vault_secret.storage_account_name,
    azurerm_key_vault_secret.storage_container_name
  ]
}

#################################################
# ROLE ASSIGNMENTS
#################################################
# Grant Function App access to Key Vault
resource "azurerm_role_assignment" "function_app_kv_secrets_user" {
  scope                = azurerm_key_vault.keyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_function_app.function_app.identity[0].principal_id
}

# Grant Function App access to Storage Account
resource "azurerm_role_assignment" "function_app_storage_blob_data_contributor" {
  scope                = azurerm_storage_account.storage_account.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_function_app.function_app.identity[0].principal_id
}

# Grant Function App access to SQL Database
resource "azurerm_role_assignment" "function_app_sql_contributor" {
  scope                = azurerm_mssql_server.sql_server.id
  role_definition_name = "SQL DB Contributor"
  principal_id         = azurerm_linux_function_app.function_app.identity[0].principal_id
}
