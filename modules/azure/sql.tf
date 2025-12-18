/*
 * SQL DATABASE CONFIGURATION - CORE MODULE
 * ========================================
 * This file contains the SQL Server and Database configuration
 */

#################################################
# SQL SERVER
#################################################
resource "azurerm_mssql_server" "sql_server" {
  name                         = "sql01${local.suffix_lower}"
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

  tags = local.common_tags
}

#################################################
# SQL DATABASE
#################################################
resource "azurerm_mssql_database" "sql_db" {
  name           = "sqldb01${local.suffix_lower}"
  server_id      = azurerm_mssql_server.sql_server.id
  collation      = "SQL_Latin1_General_CP1_CI_AS"
  max_size_gb    = 2
  sku_name       = "Basic"
  zone_redundant = false

  tags = local.common_tags
}

#################################################
# FIREWALL RULES
#################################################
# Allow Azure services
resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Allow developer IP
resource "azurerm_mssql_firewall_rule" "allow_dev_ip" {
  name             = "AllowDeveloperIP"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = var.dev_ip_address
  end_ip_address   = var.dev_ip_address
}

#################################################
# VIRTUAL NETWORK RULE
#################################################
resource "azurerm_mssql_virtual_network_rule" "sql_vnet_rule" {
  name      = "sql-vnet-rule"
  server_id = azurerm_mssql_server.sql_server.id
  subnet_id = azurerm_subnet.backend_subnet.id
}
