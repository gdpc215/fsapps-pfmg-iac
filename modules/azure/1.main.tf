/*
 * CORE INFRASTRUCTURE MODULE
 * =========================
 * This module handles the core Azure infrastructure for PFMG's platform
 */

# Define required providers for this module
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    azapi = {
      source = "azure/azapi"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }
}

# Get current Azure context information
data "azurerm_client_config" "current" {}

# Get current client configuration
data "azuread_client_config" "current" {}

# Get the current subscription
data "azurerm_subscription" "current" {}