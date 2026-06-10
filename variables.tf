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