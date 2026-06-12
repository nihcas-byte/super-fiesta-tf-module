variable "location" {
  description = "Location of the resource group"
  default     = "centralindia"
}

variable "nsg_name" {
  description = "Name of the resource group"
  default     = "nsg_app"
}

variable "rg_name" {
  description = "Name of the resource group"
}

variable "vnet_name" {
  description = "Name of virtual network1"
}

variable "address_space" {
  description = "CIDR address space of virtual network1"
}

variable "subnets" {
  description = "name and CIDR block range of subnets"
}

variable "vnet_name2" {
  description = "Name of virtual network2"
}

variable "address_space2" {
  description = "CIDR address space of virtual network2"
}

variable "public_ip_name" {
  description = "Public IP variable values"
}

variable "allocation_method" {
  description = "Allocation method for the public IP"
}

variable "sku" {
  description = "SKU for the public IP"
}


variable "bastion_hosts" {
  description = "Bastion Host variable values"
  type        = map(any)
}