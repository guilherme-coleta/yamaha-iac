# Resource Group
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

# Network
output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = var.network_isolation ? module.network[0].vnet_id : null
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = var.network_isolation ? module.network[0].vnet_name : null
}

# Azure OpenAI
output "openai_id" {
  description = "ID of the Azure OpenAI resource"
  value       = module.ai_services.openai_id
}

output "openai_name" {
  description = "Name of the Azure OpenAI resource"
  value       = module.ai_services.openai_name
}

output "openai_endpoint" {
  description = "Endpoint of the Azure OpenAI resource"
  value       = module.ai_services.openai_endpoint
}

output "chat_gpt_deployment_name" {
  description = "Name of the ChatGPT deployment"
  value       = var.chat_gpt_deployment_name
}

output "embedding_deployment_name" {
  description = "Name of the embedding deployment"
  value       = var.embedding_deployment_name
}

# AI Search
output "search_id" {
  description = "ID of the AI Search resource"
  value       = module.search.search_id
}

output "search_name" {
  description = "Name of the AI Search resource"
  value       = module.search.search_name
}

output "search_endpoint" {
  description = "Endpoint of the AI Search resource"
  value       = module.search.search_endpoint
}

# Storage
output "storage_account_id" {
  description = "ID of the Storage Account"
  value       = module.storage.storage_account_id
}

output "storage_account_name" {
  description = "Name of the Storage Account"
  value       = module.storage.storage_account_name
}

output "storage_container_name" {
  description = "Name of the storage container"
  value       = module.storage.container_name
}

# Cosmos DB
output "cosmos_account_id" {
  description = "ID of the Cosmos DB account"
  value       = module.database.cosmos_account_id
}

output "cosmos_account_name" {
  description = "Name of the Cosmos DB account"
  value       = module.database.cosmos_account_name
}

output "cosmos_endpoint" {
  description = "Endpoint of the Cosmos DB account"
  value       = module.database.cosmos_endpoint
}

output "cosmos_database_name" {
  description = "Name of the Cosmos DB database"
  value       = var.azure_cosmos_database_name
}

# Key Vault
output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = module.security.key_vault_id
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = module.security.key_vault_name
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = module.security.key_vault_uri
}

# Application Insights
output "app_insights_id" {
  description = "ID of Application Insights"
  value       = module.monitoring.app_insights_id
}

output "app_insights_name" {
  description = "Name of Application Insights"
  value       = module.monitoring.app_insights_name
}

output "app_insights_connection_string" {
  description = "Connection string for Application Insights"
  value       = module.monitoring.app_insights_connection_string
  sensitive   = true
}

output "app_insights_instrumentation_key" {
  description = "Instrumentation key for Application Insights"
  value       = module.monitoring.app_insights_instrumentation_key
  sensitive   = true
}

# App Service Plan
output "app_service_plan_id" {
  description = "ID of the App Service Plan"
  value       = module.compute.app_service_plan_id
}

output "app_service_plan_name" {
  description = "Name of the App Service Plan"
  value       = module.compute.app_service_plan_name
}

# App Service (Frontend)
output "app_service_id" {
  description = "ID of the App Service"
  value       = module.compute.app_service_id
}

output "app_service_name" {
  description = "Name of the App Service"
  value       = module.compute.app_service_name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.compute.app_service_default_hostname
}

output "app_service_url" {
  description = "URL of the App Service"
  value       = "https://${module.compute.app_service_default_hostname}"
}

# Orchestrator Function
output "orchestrator_function_id" {
  description = "ID of the orchestrator function app"
  value       = module.compute.orchestrator_function_id
}

output "orchestrator_function_name" {
  description = "Name of the orchestrator function app"
  value       = module.compute.orchestrator_function_name
}

output "orchestrator_function_default_hostname" {
  description = "Default hostname of the orchestrator function app"
  value       = module.compute.orchestrator_function_default_hostname
}

output "orchestrator_function_url" {
  description = "URL of the orchestrator function app"
  value       = "https://${module.compute.orchestrator_function_default_hostname}"
}

# Data Ingestion Function
output "data_ingestion_function_id" {
  description = "ID of the data ingestion function app"
  value       = module.compute.data_ingestion_function_id
}

output "data_ingestion_function_name" {
  description = "Name of the data ingestion function app"
  value       = module.compute.data_ingestion_function_name
}

output "data_ingestion_function_default_hostname" {
  description = "Default hostname of the data ingestion function app"
  value       = module.compute.data_ingestion_function_default_hostname
}

output "data_ingestion_function_url" {
  description = "URL of the data ingestion function app"
  value       = "https://${module.compute.data_ingestion_function_default_hostname}"
}

# Load Testing
output "load_testing_id" {
  description = "ID of the Load Testing resource"
  value       = var.provision_load_testing ? module.load_testing[0].load_testing_id : null
}

output "load_testing_name" {
  description = "Name of the Load Testing resource"
  value       = var.provision_load_testing ? module.load_testing[0].load_testing_name : null
}

# VM
output "vm_id" {
  description = "ID of the Data Science VM"
  value       = var.deploy_vm ? module.vm[0].vm_id : null
}

output "vm_name" {
  description = "Name of the Data Science VM"
  value       = var.deploy_vm ? module.vm[0].vm_name : null
}
