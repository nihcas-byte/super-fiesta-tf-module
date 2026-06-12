module "mod_bastion_host" {
  source         = "./modules/azurerm_bastion_host"
  
  rg_location    = module.mod_resource_group.rg_location
  rg_name        = module.mod_resource_group.rg_name
  
  for_each       = var.bastion_hosts
  bastion_name   = each.value.bastion_name
  ip_config_name = each.value.ip_config_name

  subnet_id      = module.mod_subnet["AzureBastionSubnet"].subnet_id
  public_ip_id   = module.mod_public_ip.public_ip_id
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
  
  rg_name = module.mod_resource_group.rg_name
  vnet1_name = module.mod_virtual_network1.vnet_name
  vnet2_name = module.mod_virtual_network2.vnet_name
  vnet1_id = module.mod_virtual_network1.vnet_id
  vnet2_id = module.mod_virtual_network2.vnet_id
  
}

module "mod_public_ip" {
  source            = "./modules/azurerm_public_ip"
  public_ip_name    = var.public_ip_name
  allocation_method = var.allocation_method
  sku               = var.sku
  rg_name           = module.mod_resource_group.rg_name
  rg_location       = module.mod_resource_group.rg_location
}

# Associating NSG to Frontend Subnet
resource "azurerm_subnet_network_security_group_association" "attach-nsg-to-frontend-subnet" {
  subnet_id                 = module.mod_subnet["frontend-subnet"].subnet_id
  network_security_group_id = module.mod_nsg.nsg_id
}
