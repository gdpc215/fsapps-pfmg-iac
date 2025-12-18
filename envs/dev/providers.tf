/*
 * TERRAFORM PROVIDERS CONFIGURATION
 * ================================
 * This file defines the Terraform providers and their configurations
 * required for the Eatsy Azure infrastructure deployment.
 */

#################################################
# 1. PROVIDER REQUIREMENTS
#################################################
terraform {
  required_providers {
    # Azure Resource Manager provider for Azure resources
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.113"
    }

    # Azure Active Directory provider for identity management
    azuread = {
      source  = "hashicorp/azuread",
      version = "~> 2.50"
    }

    # Azure API provider for advanced Azure resources 
    azapi = {
      source  = "azure/azapi",
      version = "~> 2.0"
    }

    # Random provider for generating random values
    random = {
      source  = "hashicorp/random",
      version = "~> 3.6"
    }

    # TLS provider for generating TLS keys
    tls = {
      source  = "hashicorp/tls",
      version = "~> 4.0"
    }

    # Cloudflare provider for managing Cloudflare resources
    cloudflare = {
      source  = "cloudflare/cloudflare",
      version = "~> 5"
    }

    # GitHub provider for managing GitHub resources
    github = {
      source  = "integrations/github",
      version = "~> 6.4"
    }
  }
}

#################################################
# 2. PROVIDER CONFIGURATIONS
#################################################
# Azure Resource Manager provider configuration
provider "azurerm" {
  features {}
  subscription_id = var.deployment_subscription_id
}

# Alias provider -> Subscription IAAC (Key Vault + tfstate)
provider "azurerm" {
  features {}
  alias           = "iaac"
  subscription_id = var.iasp_subscription_id
}

# Azure Active Directory provider configuration
provider "azuread" {
  # NOTE: Environment Variables can also be used for Service Principal authentication
  # Terraform also supports authenticating via the Azure CLI too.
  # See official docs for more info: https://registry.terraform.io/providers/hashicorp/azuread/latest/docs

  # client_id     = "..."
  # client_secret = "..."
  # tenant_id     = "..."
}

# Random provider configuration
provider "random" {}

# Azure API provider configuration
provider "azapi" {}

# Auth via env vars:
#   $env:CLOUDFLARE_API_TOKEN  (Cloudflare)
provider "cloudflare" {}

# Auth via env vars:
#   $env:GITHUB_TOKEN          (GitHub)
provider "github" {
  owner = local.github_user
}

#################################################
# 3. AZURE RESOURCE PROVIDER REGISTRATION
#################################################
# Register Microsoft.App provider for Container Apps
resource "azurerm_resource_provider_registration" "app_provider" {
  name = "Microsoft.App"
}

# Local variable to track provider registration status
locals {
  providers_registered = azurerm_resource_provider_registration.app_provider.id
}

# terraform import azurerm_resource_provider_registration.app_provider /subscriptions/1f4201a4-47d2-41d5-bc64-284406236325/providers/Microsoft.App
