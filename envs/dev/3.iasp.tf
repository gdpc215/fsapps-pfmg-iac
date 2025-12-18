#################################################
# INFRASTRUCTURE SUPPORT CONNECTION
#################################################

variable "iasp_subscription_id" {
  description = "Subscription ID of the Infrastructure Support Subscription"
  type        = string
  default     = "3d50f034-9811-44a4-8d8f-2ffd7e08595f"
}

variable "iasp_keyvault_name" {
  description = "KeyVault name in the Infrastructure Support Subscription"
  type        = string
  default     = "akvt01eu2iaspprd"
}

variable "iasp_resourcegroup_name" {
  description = "Resource group name of the KeyVault in the Infrastructure Support Subscription"
  type        = string
  default     = "RSGR01EU2IASPPRD"
}

variable "iasp_storage_account_name" {
  description = "Storage account name in the Infrastructure Support Subscription"
  type        = string
  default     = "stac01eu2iaspprd"
}

variable "iasp_vnet_table_name" {
  description = "Storage table name containing VNET configurations"
  type        = string
  default     = "vnetconfigs"
}

# Alias provider -> Subscription IASP (Key Vault + tfstate)
provider "azurerm" {
  features {}
  alias           = "iasp"
  subscription_id = var.iasp_subscription_id
}

#################################################
# SECRETS FROM IASP KEY VAULT
#################################################

# Fetch Key Vault from IASP subscription
data "azurerm_key_vault" "iasp_kv" {
  provider            = azurerm.iasp
  name                = var.iasp_keyvault_name
  resource_group_name = var.iasp_resourcegroup_name
}

# Secrets
data "azurerm_key_vault_secret" "domain_name" {
  provider     = azurerm.iasp
  name         = "domain-name"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "github_user" {
  provider     = azurerm.iasp
  name         = "github-user"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "github_pat_token" {
  provider     = azurerm.iasp
  name         = "github-pat-token"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "sql_user" {
  provider     = azurerm.iasp
  name         = "sql-default-admin-user"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "sql_pass" {
  provider     = azurerm.iasp
  name         = "sql-default-admin-pass"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "cloudflare_zone_id" {
  provider     = azurerm.iasp
  name         = "cloudflare-zone-id"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}
data "azurerm_key_vault_secret" "cloudflare_api_token" {
  provider     = azurerm.iasp
  name         = "cloudflare-api-token"
  key_vault_id = data.azurerm_key_vault.iasp_kv.id
}

locals {
  domain_name          = data.azurerm_key_vault_secret.domain_name.value
  github_user          = data.azurerm_key_vault_secret.github_user.value
  github_pat_token     = data.azurerm_key_vault_secret.github_pat_token.value
  sql_user             = data.azurerm_key_vault_secret.sql_user.value
  sql_pass             = data.azurerm_key_vault_secret.sql_pass.value
  cloudflare_zone_id   = data.azurerm_key_vault_secret.cloudflare_zone_id.value
  cloudflare_api_token = data.azurerm_key_vault_secret.cloudflare_api_token.value
}

#################################################
# VNET CONFIGURATION FROM IASP STORAGE
#################################################

# Fetch storage account from IASP subscription
data "azurerm_storage_account" "iasp_storage" {
  provider            = azurerm.iasp
  name                = var.iasp_storage_account_name
  resource_group_name = var.iasp_resourcegroup_name
}

# Fetch VNET configuration for this app_code from storage table
data "azurerm_storage_table_entity" "vnet_config" {
  provider = azurerm.iasp
  
  storage_account_name = data.azurerm_storage_account.iasp_storage.name
  table_name           = var.iasp_vnet_table_name
  partition_key        = var.app_code
  row_key              = "1"
}

# Extract values from storage table entity
locals {
  # VNET CIDR block from storage table
  vnet_address_space = [data.azurerm_storage_table_entity.vnet_config.entity["vnet"]]
  backend_subnet_prefix = [data.azurerm_storage_table_entity.vnet_config.entity["vnet"]]
  
  # Calculate backend subnet as first /26 of the /24 VNET
  # For example: if vnet is 10.1.0.0/24, backend subnet will be 10.1.0.0/26
  # backend_subnet_prefix = [cidrsubnet(local.vnet_address_space[0], 2, 0)]
}