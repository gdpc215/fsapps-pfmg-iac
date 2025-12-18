### Cloudflare Variables

# Cloudflare Zone ID for your domain
variable "zone_id" {
  description = "Cloudflare Zone ID for your domain"
  type        = string
}

variable "environment" {
  description = "Environment name for the deployment (DEV, TEST, PROD)"
  type        = string
}

variable "app_code" {
  description = "Code name for the application"
  type        = string
}

# Function App record
variable "api_function_subdomain" {
  description = "Subdomain for the Function App, e.g., 'func' for func.yourdomain.com"
  type        = string
}
variable "api_function_target" {
  description = "Target hostname for the Function App, e.g., module.azure.function_app_default_hostname"
  type        = string
}
variable "api_function_component_name" {
  description = "Component name for the Function App, e.g., module.azure.function_app_name"
  type        = string
}
# TXT validation for Function Apps (optional but recommended)
variable "api_function_txt_value" {
  description = "TXT record value for Function App domain verification"
  type        = string
  default     = null
}

# Gmail Connector Function App record
variable "gmail_connector_function_subdomain" {
  description = "Subdomain for the Gmail Connector Function App, e.g., 'gmail' for gmail.yourdomain.com"
  type        = string
}
variable "gmail_connector_function_target" {
  description = "Target hostname for the Gmail Connector Function App, e.g., module.azure.function_app_default_hostname"
  type        = string
}
variable "gmail_connector_function_component_name" {
  description = "Component name for the Gmail Connector Function App, e.g., module.azure.function_app_name"
  type        = string
}
# TXT validation for Gmail Connector Function App (optional but recommended)
variable "gmail_connector_function_txt_value" {
  description = "TXT record value for Gmail Connector Function App domain verification"
  type        = string
  default     = null
}


# Static Web App (General Site)
variable "swa_app_subdomain" {
  description = "Subdomain for the Static Web App, e.g., 'app' or 'app-dev'"
  type        = string
}
variable "swa_app_target" {
  description = "Default hostname for the Static Web App"
  type        = string
}
variable "swa_app_component_name" {
  description = "Component name for the Static Web App"
  type        = string
}

# Apex (root) record -> Static Web App
variable "root_target" {
  description = "Target hostname for the apex/root domain, typically the Static Web App default hostname"
  type        = string
}
variable "apex_subdomain" {
  description = "Subdomain for apex record, typically '@' for root"
  type        = string
  default     = "@"
}

# Whether to enable Cloudflare proxy (CDN) for the DNS records
variable "proxy_enabled" {
  description = "Enable Cloudflare proxy (CDN) for the DNS records"
  type        = bool
  default     = true
}
