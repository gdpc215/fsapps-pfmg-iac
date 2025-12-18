#################################################
# RESOURCE GROUPS
#################################################

# Main resource group - contains all application resources
resource "azurerm_resource_group" "main_rg" {
  name     = "RSGR01${local.suffix_upper}"
  location = var.location
  tags     = local.common_tags
}