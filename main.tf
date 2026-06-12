terraform {
  required_version = "1.14.6"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.72.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-st-terraform-state"
    storage_account_name = "tfstate10062026in"
    container_name       = "terraform-state"
    key                  = "10jun26.terraform.tfstate"
  }
}