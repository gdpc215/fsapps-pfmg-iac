#################################################
# Variables and Secrets for GitHub Repositories
#################################################

locals {
  frontend_repo_name = "fsapps-pfmg-angular-frontend"
  backend_repo_name  = "fsapps-pfmg-java-backend"

  secret_tenant_id       = "AZURE_TENANT_ID"
  secret_subscription_id = "AZURE_SUBSCRIPTION_ID"
  secret_client_id       = "AZURE_CLIENT_ID"
  secret_ghcr_pat        = "GHCR_PAT"

  env_api_url        = "API_URL"
  env_principal_id   = "AZURE_PRINCIPAL_ID"
  env_swa_deploy_key = "AZURE_SWA_DEPLOY_KEY"
}

################
# BACKEND REPO
################
# Secrets
resource "github_actions_secret" "java_backend_tenant" {
  repository      = local.backend_repo_name
  secret_name     = local.secret_tenant_id
  plaintext_value = var.tenant_id
}
resource "github_actions_secret" "java_backend_subscription" {
  repository      = local.backend_repo_name
  secret_name     = local.secret_subscription_id
  plaintext_value = var.subscription_id
}
resource "github_actions_secret" "java_backend_client_id" {
  repository      = local.backend_repo_name
  secret_name     = local.secret_client_id
  plaintext_value = var.sp_client_id
}
resource "github_actions_secret" "java_backend_ghcr_pat" {
  repository      = local.backend_repo_name
  secret_name     = local.secret_ghcr_pat
  plaintext_value = var.github_pat_token
}

# Environment
resource "github_repository_environment" "java_backend_env" {
  repository  = local.backend_repo_name
  environment = var.environment
}
resource "github_actions_environment_secret" "java_backend_api_url" {
  repository      = github_repository_environment.java_backend_env.repository
  environment     = github_repository_environment.java_backend_env.environment
  secret_name     = local.env_api_url
  plaintext_value = var.api_url
}
resource "github_actions_environment_secret" "java_backend_principal" {
  repository      = github_repository_environment.java_backend_env.repository
  environment     = github_repository_environment.java_backend_env.environment
  secret_name     = local.env_principal_id
  plaintext_value = var.sp_principal_id
}

################
# FRONTEND REPO
################
# Secrets
resource "github_actions_secret" "angular_frontend_tenant" {
  repository      = local.frontend_repo_name
  secret_name     = local.secret_tenant_id
  plaintext_value = var.tenant_id
}
resource "github_actions_secret" "angular_frontend_subscription" {
  repository      = local.frontend_repo_name
  secret_name     = local.secret_subscription_id
  plaintext_value = var.subscription_id
}
resource "github_actions_secret" "angular_frontend_client_id" {
  repository      = local.frontend_repo_name
  secret_name     = local.secret_client_id
  plaintext_value = var.sp_client_id
}
resource "github_actions_secret" "angular_frontend_ghcr_pat" {
  repository      = local.frontend_repo_name
  secret_name     = local.secret_ghcr_pat
  plaintext_value = var.github_pat_token
}

# Environment
resource "github_repository_environment" "angular_frontend_env" {
  repository  = local.frontend_repo_name
  environment = var.environment
}
resource "github_actions_environment_secret" "angular_frontend_api_url" {
  repository      = github_repository_environment.angular_frontend_env.repository
  environment     = github_repository_environment.angular_frontend_env.environment
  secret_name     = local.env_api_url
  plaintext_value = var.api_url
}
resource "github_actions_environment_secret" "angular_frontend_principal" {
  repository      = github_repository_environment.angular_frontend_env.repository
  environment     = github_repository_environment.angular_frontend_env.environment
  secret_name     = local.env_principal_id
  plaintext_value = var.sp_principal_id
}
resource "github_actions_environment_secret" "angular_frontend_swa_deploy_key" {
  repository      = github_repository_environment.angular_frontend_env.repository
  environment     = github_repository_environment.angular_frontend_env.environment
  secret_name     = local.env_swa_deploy_key
  plaintext_value = var.swa_deploy_business_general
}
