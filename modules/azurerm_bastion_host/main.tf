resource "azurerm_bastion_host" "bastion_host" {
  name                = var.bastion_name
  location            = var.rg_location
  resource_group_name = var.rg_name

  ip_configuration {
    name                 = var.ip_config_name
    subnet_id            = var.subnet_id
    public_ip_address_id = var.public_ip_id
  }

}