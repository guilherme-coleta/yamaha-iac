variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "key_vault_name" {
  description = "Name of the Key Vault"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
}

variable "principal_id" {
  description = "Principal ID for access policies"
  type        = string
}

variable "network_isolation" {
  description = "Enable network isolation"
  type        = bool
  default     = false
}

variable "subnet_id" {
  description = "Subnet ID for private endpoint"
  type        = string
  default     = null
}

variable "reuse_keyvault" {
  description = "Reuse existing Key Vault"
  type        = bool
  default     = false
}

variable "existing_keyvault_resource_group" {
  description = "Resource group of existing Key Vault"
  type        = string
  default     = ""
}

variable "existing_keyvault_name" {
  description = "Name of existing Key Vault"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
