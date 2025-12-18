/*
 * TERRAFORM VARIABLES CONFIGURATION - CORE MODULE
 * ===============================
 * This file defines the input variables used throughout the core
 * infrastructure module for PFMG's Azure deployment.
 */

#################################################
# 2. ENVIRONMENT CONFIGURATION
#################################################
variable "app_code" {
  description = "Code name for the application"
  type        = string
}

variable "environment" {
  description = "Environment name for the deployment (DEV, TEST, PROD)"
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment"
  type        = string
}

variable "location_short" {
  description = "Short code for the Azure region (e.g., 'eu2' for East US 2)"
  type        = string
}

#################################################
# 3. NETWORK CONFIGURATION
#################################################
variable "vnet_address_space" {
  description = "Address space for the backend virtual network"
  type        = list(string)
}

variable "backend_subnet_prefix" {
  description = "Address prefix for the backend subnet"
  type        = list(string)
}

variable "dev_ip_address" {
  description = "Developer's IP address for development access"
  type        = string
}

#################################################
# 4. SECRETS
#################################################
variable "domain_name" {
  description = "Domain name for the application"
  type        = string
}

variable "github_user" {
  description = "GitHub username for accessing private repositories"
  type        = string
}

variable "github_pat_token" {
  description = "GitHub Personal Access Token for authentication"
  type        = string
  sensitive   = true
}

variable "sql_user" {
  description = "SQL database admin username"
  type        = string
}

variable "sql_pass" {
  description = "SQL database admin password"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for DNS management"
  type        = string
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token for DNS management"
  type        = string
  sensitive   = true
}

#################################################
# 5. INTEGRATIONS
#################################################
# variable "supabase_url" {
#   description = "Supabase URL for the database connection"
#   type        = string
#   sensitive   = true
#   default     = null
# }

# variable "supabase_key" {
#   description = "Supabase API key for authentication"
#   type        = string
#   sensitive   = true
#   default     = null
# }

#################################################
# Derived variables using locals
locals {
  # Environment abbreviation
  env_lower = lower(var.environment)
  env_upper = upper(var.environment)

  location_short_lower = lower(var.location_short)
  location_short_upper = upper(var.location_short)

  app_code_lower = lower(var.app_code)
  app_code_upper = upper(var.app_code)

  suffix_lower   = "${lower(var.location_short)}${lower(var.app_code)}${lower(var.environment)}"
  suffix_upper   = "${upper(var.location_short)}${upper(var.app_code)}${upper(var.environment)}"
}

#################################################
# Tagging configuration
# - project     : Application/project identifier (uppercase)
# - environment : Deployment environment (lowercase: dev, prd)
# - location    : Azure region short code (lowercase)
# - managed_by  : Infrastructure management tool (Terraform)
#
# Tags are applied via: tags = local.common_tags
locals {
  common_tags = {
    project     = upper(var.app_code)
    environment = lower(var.environment)
    location    = lower(var.location_short)
    managed_by  = "Terraform"
  }
}
