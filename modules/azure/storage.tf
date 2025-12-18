/*
 * STORAGE CONFIGURATION - CORE MODULE
 * ===================================
 * This file contains the storage account and container configuration
 */

#################################################
# STORAGE ACCOUNT
#################################################
# Storage Account (public-facing content)
resource "azurerm_storage_account" "storage_account" {
  name                     = "stac01${local.suffix_lower}"
  resource_group_name      = azurerm_resource_group.main_rg.name
  location                 = azurerm_resource_group.main_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # Enhanced CORS configuration for image uploads
  blob_properties {
    cors_rule {
      allowed_origins    = ["*"] # More permissive for development
      allowed_methods    = ["GET", "POST", "PUT", "DELETE", "HEAD", "OPTIONS"]
      allowed_headers    = ["*"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  }
  tags = local.common_tags

  # Extended timeouts for reliable deployment
  timeouts {
    create = "90m"
    read   = "5m"
    update = "60m"
    delete = "60m"
  }
}

# Images container
resource "azapi_resource" "container" {
  type = "Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01"
  body = {
    properties = {
      publicAccess = "Blob"
    }
  }
  name                      = "files"
  parent_id                 = "${azurerm_storage_account.storage_account.id}/blobServices/default"
  schema_validation_enabled = true
  provider                  = azapi
}

# Grant Container App access to the images storage account
resource "azurerm_role_assignment" "container_app_storage_access" {
  scope                = azurerm_storage_account.storage_account.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [
    azurerm_storage_account.storage_account
  ]
}