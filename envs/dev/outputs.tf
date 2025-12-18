#################################################
# OUTPUTS
#################################################

output "subscription_id" {
  value = module.azure.subscription_id
}
output "tenant_id" {
  value = module.azure.tenant_id
}

output "service_principal_client_id" {
  sensitive = true
  value     = module.azure.service_principal_client_id
}
output "service_principal_client_secret" {
  sensitive = true
  value     = module.azure.service_principal_client_secret
}