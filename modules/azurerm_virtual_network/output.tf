output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "vnet_guid" {
  value = azurerm_virtual_network.vnet.guid
}

output "vnet_name" {
  value = azurerm_virtual_network.vnet.name
}

output "vnet_subnets" {
  value = azurerm_virtual_network.vnet.subnet
}