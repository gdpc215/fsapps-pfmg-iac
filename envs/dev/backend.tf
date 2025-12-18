terraform {
  backend "azurerm" {
    resource_group_name  = "RSGR01EU2IASPPRD"
    storage_account_name = "stac01eu2iaspprd"
    container_name       = "tfstate"
    key                  = "pfmg-dev.tfstate"
    use_azuread_auth     = true
  }
}