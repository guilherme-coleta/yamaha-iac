variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
}

variable "ai_subnet_prefix" {
  description = "Address prefix for AI subnet"
  type        = string
}

variable "app_integration_subnet_prefix" {
  description = "Address prefix for app integration subnet"
  type        = string
}

variable "app_service_subnet_prefix" {
  description = "Address prefix for app service subnet"
  type        = string
}

variable "database_subnet_prefix" {
  description = "Address prefix for database subnet"
  type        = string
}

variable "bastion_subnet_prefix" {
  description = "Address prefix for bastion subnet"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
