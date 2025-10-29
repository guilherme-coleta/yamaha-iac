variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "app_service_plan_name" {
  type = string
}

variable "app_service_plan_sku" {
  type = string
}

variable "app_service_name" {
  type = string
}

variable "orchestrator_function_name" {
  type = string
}

variable "data_ingestion_function_name" {
  type = string
}

variable "orchestrator_storage_name" {
  type = string
}

variable "ingestion_storage_name" {
  type = string
}

variable "functions_runtime" {
  type = string
}

variable "functions_runtime_version" {
  type = string
}

variable "app_insights_connection_string" {
  type      = string
  sensitive = true
}

variable "app_insights_instrumentation_key" {
  type      = string
  sensitive = true
}

variable "openai_endpoint" {
  type = string
}

variable "openai_api_version" {
  type = string
}

variable "search_endpoint" {
  type = string
}

variable "storage_account_name" {
  type = string
}

variable "cosmos_endpoint" {
  type = string
}

variable "cosmos_database_name" {
  type = string
}

variable "key_vault_uri" {
  type = string
}

variable "chat_gpt_deployment_name" {
  type = string
}

variable "embedding_deployment_name" {
  type = string
}

variable "chunk_num_tokens" {
  type = number
}

variable "chunk_min_size" {
  type = number
}

variable "chunk_token_overlap" {
  type = number
}

variable "network_isolation" {
  type    = bool
  default = false
}

variable "app_integration_subnet_id" {
  type    = string
  default = null
}

variable "app_service_subnet_id" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
