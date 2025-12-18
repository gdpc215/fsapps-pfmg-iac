### GitHub Variables
variable "github_user" {
  description = "GitHub organization or repository owner"
  type        = string
}

variable "environment" {
  description = "GitHub environment name (e.g., dev, staging, production)"
  type        = string
}

variable "app_code" {
  description = "Code name for the application"
  type        = string
}

variable "tenant_id" {
  description = "Azure Active Directory tenant ID"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "sp_client_id" {
  description = "Service Principal client ID for authentication"
  type        = string
}

variable "sp_principal_id" {
  description = "Service Principal object ID"
  type        = string
}

variable "github_pat_token" {
  description = "GitHub Container Registry token for authentication"
  type        = string
}

variable "swa_deploy_business_general" {
  description = "Static Web App deployment token for general site"
  type        = string
}

variable "api_url" {
  description = "Static Web App deployment token for admin site"
  type        = string
}