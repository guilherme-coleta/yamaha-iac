variable "principal_id" {
  description = "User principal ID"
  type        = string
}

variable "openai_id" {
  description = "Azure OpenAI resource ID"
  type        = string
}

variable "search_id" {
  description = "AI Search resource ID"
  type        = string
}

variable "storage_id" {
  description = "Storage Account resource ID"
  type        = string
}

variable "cosmos_id" {
  description = "Cosmos DB resource ID"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault resource ID"
  type        = string
}

variable "orchestrator_principal_id" {
  description = "Orchestrator Function principal ID"
  type        = string
}

variable "data_ingestion_principal_id" {
  description = "Data Ingestion Function principal ID"
  type        = string
}

variable "app_service_principal_id" {
  description = "App Service principal ID"
  type        = string
}
