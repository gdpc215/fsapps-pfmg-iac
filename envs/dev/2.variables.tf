/*
 * TERRAFORM VARIABLES CONFIGURATION
 * ===============================
 * This file defines the input variables used throughout the Eatsy
 * Azure infrastructure deployment.
 */

#################################################
# 1. ENVIRONMENT CONFIGURATION
#################################################
variable "app_code" {
  description = "Code name for the application"
  type        = string
}

variable "deployment_subscription_id" {
  description = "Subscription ID of the target deployment subscription"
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
# 2. NETWORK CONFIGURATION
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
# 3. INTEGRATIONS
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

variable "cloudflare_dns_proxy_enabled" {
  description = "Enable Cloudflare DNS proxying"
  type        = bool
  default     = true
}