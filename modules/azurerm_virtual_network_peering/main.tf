resource "azurerm_virtual_network_peering" "vnet_peering_1" {
  name                      = "peer_vnet1_to_vnet2"
  resource_group_name       = var.rg_name
  virtual_network_name      = var.vnet1_name
  remote_virtual_network_id = var.vnet2_id
}

resource "azurerm_virtual_network_peering" "vnet_peering_2" {
  name                      = "peer_vnet2_to_vnet1"
  resource_group_name       = var.rg_name
  virtual_network_name      = var.vnet2_name
  remote_virtual_network_id = var.vnet1_id
}