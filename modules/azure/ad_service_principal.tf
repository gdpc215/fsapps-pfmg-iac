#################################################
# SERVICE PRINCIPAL FOR GITHUB ACTIONS
#################################################

# Create Azure AD Application for GitHub Actions
resource "azuread_application" "svpr01" {
  display_name = "SVPR01${local.suffix_upper}"
  owners       = [data.azuread_client_config.current.object_id]
}

# Create client secret
resource "azuread_application_password" "svpr01_client_secret" {
  application_id    = azuread_application.svpr01.id
  display_name      = "GitHub Actions Client Secret"
  end_date_relative = "17520h"
}

# Create Service Principal associated with the application
resource "azuread_service_principal" "svpr01_sp" {
  client_id                    = azuread_application.svpr01.client_id
  app_role_assignment_required = false
  owners                       = [data.azuread_client_config.current.object_id]
}

#################################################
# Assign the Contributor role to the service principal for all the resource groups
resource "azurerm_role_assignment" "backend_contributor_role" {
  scope                = azurerm_resource_group.main_rg.id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.svpr01_sp.object_id
}

#################################################
# Assign the Key Vault Secrets User role to the service principal for the Key Vault
resource "azurerm_role_assignment" "identity_key_vault_secrets_role" {
  scope                = azurerm_key_vault.keyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azuread_service_principal.svpr01_sp.object_id
}

#################################################
# FEDERATED IDENTITY CREDENTIALS FOR GITHUB ACTIONS
#################################################

# Java Monolith Repository
resource "azuread_application_federated_identity_credential" "svpr01_java_dev" {
  application_object_id = azuread_application.svpr01.object_id
  audiences             = ["api://AzureADTokenExchange"]
  issuer                = "https://token.actions.githubusercontent.com"
  display_name          = "svpr01_java_dev"
  description           = "GitHub Actions OIDC credential for the Java backend repository (dev environment)"
  subject               = "repo:eatsy-peru/eatsy-back-java-monolith:environment:dev"
}

resource "azuread_application_federated_identity_credential" "svpr01_java_prod" {
  application_object_id = azuread_application.svpr01.object_id
  audiences             = ["api://AzureADTokenExchange"]
  issuer                = "https://token.actions.githubusercontent.com"
  display_name          = "svpr01_java_prod"
  description           = "GitHub Actions OIDC credential for the Java backend repository (prod environment)"
  subject               = "repo:eatsy-peru/eatsy-back-java-monolith:environment:prod"
}