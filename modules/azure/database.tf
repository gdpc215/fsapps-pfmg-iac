/*
 * SQL DATABASE CONFIGURATION - CORE MODULE
 * ========================================
 * This file contains the SQL Server and Database configuration
 */

# SQL Server
resource "azurerm_mssql_server" "sql_server" {
  name                         = "msql01${local.suffix_lower}"
  resource_group_name          = azurerm_resource_group.main_rg.name
  location                     = azurerm_resource_group.main_rg.location
  version                      = "12.0"
  administrator_login          = var.sql_user
  administrator_login_password = var.sql_pass
  minimum_tls_version          = "1.2"

  azuread_administrator {
    login_username = data.azurerm_client_config.current.object_id
    object_id      = data.azurerm_client_config.current.object_id
  }

  # Allow Azure services access
  public_network_access_enabled = true

  tags = local.common_tags
}

# SQL Database
resource "azurerm_mssql_database" "sql_db" {
  name      = "MSDB01${local.suffix_upper}"
  server_id = azurerm_mssql_server.sql_server.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb    = 2
  sku_name       = "Basic"
  zone_redundant = false

  # Configure backup retention
  short_term_retention_policy {
    retention_days = 7
  }

  tags = local.common_tags
}

# Azure services access rule
resource "azurerm_mssql_firewall_rule" "sql_server_firewall_rule_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Developer access rule
resource "azurerm_mssql_firewall_rule" "sql_server_firewall_rule_developer" {
  name             = "AllowDeveloperAccess"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = var.dev_ip_address
  end_ip_address   = var.dev_ip_address
}

resource "azurerm_mssql_virtual_network_rule" "sql_vnet_rule" {
  name      = "sql-vnet-rule"
  server_id = azurerm_mssql_server.sql_server.id
  subnet_id = azurerm_subnet.backend_subnet.id
}
