output "rg_name" {
  value = module.mod_resource_group.rg_name
}

output "rg_id" {
  value = module.mod_resource_group.rg_id
}

output "rg_location" {
  value = module.mod_resource_group.rg_location
}

output "vnet_id" {
  value = module.mod_virtual_network1.vnet_id
}

output "vnet_guid" {
  value = module.mod_virtual_network1.vnet_guid
}

output "vnet_subnets" {
  value = module.mod_virtual_network1.vnet_subnets
}

output "subnet_ids" {
  value = [for subnet in module.mod_subnet : subnet.subnet_id]
}

output "public_ip_id" {
  value = module.mod_public_ip.public_ip_id
}

output "public_ip_address" {
  value = module.mod_public_ip.public_ip_address
}