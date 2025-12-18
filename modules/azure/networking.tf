#################################################
# NETWORKING CONFIGURATION
#################################################

# Virtual Network for backend API services
resource "azurerm_virtual_network" "main_vnet" {
  name                = "VNET01${local.suffix_upper}"
  resource_group_name = azurerm_resource_group.main_rg.name
  location            = azurerm_resource_group.main_rg.location
  address_space       = var.vnet_address_space
  tags                = local.common_tags
}

# Consolidated subnet for all backend services
resource "azurerm_subnet" "backend_subnet" {
  name                 = "SNET01${local.suffix_upper}"
  resource_group_name  = azurerm_resource_group.main_rg.name
  virtual_network_name = azurerm_virtual_network.main_vnet.name
  address_prefixes     = var.backend_subnet_prefix

  # Add service endpoints for all required services
  service_endpoints = [
    "Microsoft.Storage",  # For Storage Accounts
    "Microsoft.KeyVault", # For Key Vault
    "Microsoft.Sql"       # For SQL Database
  ]
}

# Network Security Group with simplified rules for development
resource "azurerm_network_security_group" "backend_nsg" {
  name                = "NSGR01${local.suffix_upper}"
  location            = azurerm_resource_group.main_rg.location
  resource_group_name = azurerm_resource_group.main_rg.name

  # Allow HTTP, HTTPS, and API traffic from anywhere (dev)
  security_rule {
    name                       = "AllowInboundWeb"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["80", "443", "8080"]
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Allow SSH only from developer IP
  security_rule {
    name                       = "AllowSSHFromDev"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_ranges    = ["22"]
    source_address_prefix      = var.dev_ip_address
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

# Associate NSG with the backend subnet
resource "azurerm_subnet_network_security_group_association" "backend_subnet_nsg" {
  subnet_id                 = azurerm_subnet.backend_subnet.id
  network_security_group_id = azurerm_network_security_group.backend_nsg.id
}