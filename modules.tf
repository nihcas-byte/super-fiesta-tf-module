module "mod_bastion_host" {
  source = "./modules/azurerm_bastion_host"
}

module "mod_nsg" {
  source   = "./modules/azurerm_network_security_group"
  location = module.mod_resource_group.rg_location
  nsg_name = var.nsg_name
  rg_name  = module.mod_resource_group.rg_name
}

module "mod_resource_group" {
  source   = "./modules/azurerm_resource_group"
  location = var.location
  rg_name  = var.rg_name
}

module "mod_subnet" {
  source        = "./modules/azurerm_subnet"
  for_each      = var.subnets
  subnet_name   = each.key
  subnet_prefix = each.value
  vnet_name     = module.mod_virtual_network1.vnet_name
  rg_name       = module.mod_resource_group.rg_name

}

module "mod_virtual_network1" {
  source        = "./modules/azurerm_virtual_network"
  vnet_name     = var.vnet_name
  rg_location   = module.mod_resource_group.rg_location
  rg_name       = module.mod_resource_group.rg_name
  address_space = var.address_space
}

module "mod_virtual_network2" {
  source        = "./modules/azurerm_virtual_network"
  vnet_name     = var.vnet_name2
  rg_location   = module.mod_resource_group.rg_location
  rg_name       = module.mod_resource_group.rg_name
  address_space = var.address_space2
}

module "mod_vnet_peering" {
  source = "./modules/azurerm_virtual_network_peering"

}