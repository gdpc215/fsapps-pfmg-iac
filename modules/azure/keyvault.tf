/*
 * KEYVAULT CONFIGURATION - CORE MODULE
 * ==============================
 * This file contains the Key Vault and related secrets configuration
 * for the Eatsy platform's first deployment phase.
 */

#################################################
# 1. KEYVAULT CONFIGURATION
#################################################
resource "azurerm_key_vault" "keyvault" {
  name                       = "akvt01${local.suffix_lower}"
  location                   = azurerm_resource_group.main_rg.location
  resource_group_name        = azurerm_resource_group.main_rg.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false # Easier management for development
  enable_rbac_authorization  = true

  # Network access controls
  network_acls {
    default_action = "Allow"
    bypass         = "AzureServices"
    ip_rules       = [var.dev_ip_address]
    virtual_network_subnet_ids = [
      azurerm_subnet.backend_subnet.id
    ]
  }

  tags = local.common_tags
}

# Grant current user access to Key Vault
resource "azurerm_role_assignment" "kv_current_user_role" {
  scope                = azurerm_key_vault.keyvault.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
  depends_on           = [azurerm_key_vault.keyvault]
}

# Wait for RBAC propagation so the current principal can access secrets
resource "time_sleep" "kv_rbac_propagation" {
  depends_on     = [azurerm_role_assignment.kv_current_user_role]
  create_duration = "60s"
}

#################################################
# 2. KEYVAULT SECRETS
#################################################

resource "azurerm_key_vault_secret" "domain_name" {
  name         = "domain-name"
  value        = var.domain_name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
# SQL credentials
resource "azurerm_key_vault_secret" "sql_user" {
  name         = "sql-admin-user"
  value        = var.sql_user
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "sql_pass" {
  name         = "sql-admin-pass"
  value        = var.sql_pass
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "sql_server_fqdn" {
  name         = "sql-server-fqdn"
  value        = azurerm_mssql_server.sql_server.fully_qualified_domain_name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "sql_database_name" {
  name         = "sql-database-name"
  value        = azurerm_mssql_database.sql_db.name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

# GitHub Container Registry credentials
resource "azurerm_key_vault_secret" "github_user" {
  name         = "github-user"
  value        = var.github_user
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "github_pat_token" {
  name         = "github-pat-token"
  value        = var.github_pat_token
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

# Store credentials in Key Vault for secure access
resource "azurerm_key_vault_secret" "sp_client_id" {
  name         = "sp01-client-id"
  value        = azuread_application.svpr01.client_id
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "sp_client_secret" {
  name         = "sp01-client-secret"
  value        = azuread_application_password.svpr01_client_secret.value
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "sp_tenant_id" {
  name         = "sp01-tenant-id"
  value        = data.azuread_client_config.current.tenant_id
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

# Storage container credentials
resource "azurerm_key_vault_secret" "storage_url" {
  name         = "storage-url"
  value        = azurerm_storage_account.storage_account.primary_blob_endpoint
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "storage_account_name" {
  name         = "storage-account-name"
  value        = azurerm_storage_account.storage_account.name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "storage_key" {
  name         = "storage-key"
  value        = azurerm_storage_account.storage_account.primary_access_key
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
resource "azurerm_key_vault_secret" "storage_container_name" {
  name         = "storage-container-name"
  value        = azapi_resource.container.name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

# resource "azurerm_key_vault_secret" "supabase_url" {
#   name         = "supabase-url"
#   value        = var.supabase_url
#   key_vault_id = azurerm_key_vault.keyvault.id
#   depends_on   = [time_sleep.kv_rbac_propagation]
# }
# resource "azurerm_key_vault_secret" "supabase_key" {
#   name         = "supabase-key"
#   value        = var.supabase_key
#   key_vault_id = azurerm_key_vault.keyvault.id
#   depends_on   = [time_sleep.kv_rbac_propagation]
# }

#################################################
# FUNCTION APP SECRETS
#################################################
resource "azurerm_key_vault_secret" "function_app_name" {
  name         = "function-app-name"
  value        = azurerm_linux_function_app.function_app.name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

resource "azurerm_key_vault_secret" "function_app_default_hostname" {
  name         = "function-app-default-hostname"
  value        = azurerm_linux_function_app.function_app.default_hostname
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

resource "azurerm_key_vault_secret" "function_storage_account_name" {
  name         = "function-storage-account-name"
  value        = azurerm_storage_account.function_storage.name
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}

resource "azurerm_key_vault_secret" "function_storage_connection_string" {
  name         = "function-storage-connection-string"
  value        = azurerm_storage_account.function_storage.primary_connection_string
  key_vault_id = azurerm_key_vault.keyvault.id
  depends_on   = [time_sleep.kv_rbac_propagation]
}
