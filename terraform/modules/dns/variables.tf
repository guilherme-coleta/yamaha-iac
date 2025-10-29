variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "vnet_id" {
  description = "ID of the Virtual Network"
  type        = string
}

variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "create_blob_dns" {
  description = "Create Private DNS Zone for Blob Storage"
  type        = bool
  default     = true
}

variable "create_cosmos_dns" {
  description = "Create Private DNS Zone for Cosmos DB"
  type        = bool
  default     = true
}

variable "create_keyvault_dns" {
  description = "Create Private DNS Zone for Key Vault"
  type        = bool
  default     = true
}

variable "create_websites_dns" {
  description = "Create Private DNS Zone for App Services/Functions"
  type        = bool
  default     = true
}

variable "create_cognitive_dns" {
  description = "Create Private DNS Zone for Cognitive Services"
  type        = bool
  default     = true
}

variable "create_openai_dns" {
  description = "Create Private DNS Zone for Azure OpenAI"
  type        = bool
  default     = true
}

variable "create_search_dns" {
  description = "Create Private DNS Zone for AI Search"
  type        = bool
  default     = true
}
