# Core Variables
variable "environment_name" {
  description = "Environment name used as a tag for all resources"
  type        = string
}

variable "location" {
  description = "Primary location for all resources"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group. Auto-generated if empty"
  type        = string
  default     = ""
}

variable "principal_id" {
  description = "Principal ID for RBAC assignments"
  type        = string
}

variable "deployment_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# Network Configuration
variable "network_isolation" {
  description = "Enable network isolation with VNet and private endpoints"
  type        = bool
  default     = false
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = ""
}

variable "vnet_address" {
  description = "Address space for the virtual network"
  type        = string
  default     = "10.0.0.0/23"
}

variable "ai_subnet_prefix" {
  description = "Address prefix for AI subnet"
  type        = string
  default     = "10.0.0.0/26"
}

variable "app_integration_subnet_prefix" {
  description = "Address prefix for app integration subnet"
  type        = string
  default     = "10.0.0.128/26"
}

variable "app_service_subnet_prefix" {
  description = "Address prefix for app service subnet"
  type        = string
  default     = "10.0.0.192/26"
}

variable "database_subnet_prefix" {
  description = "Address prefix for database subnet"
  type        = string
  default     = "10.0.1.0/26"
}

variable "bastion_subnet_prefix" {
  description = "Address prefix for bastion subnet"
  type        = string
  default     = "10.0.0.64/26"
}

# Azure OpenAI Configuration
variable "chat_gpt_deployment_name" {
  description = "Name of the ChatGPT deployment"
  type        = string
  default     = "chat"
}

variable "chat_gpt_model_name" {
  description = "Model name for ChatGPT"
  type        = string
  default     = "gpt-4"
}

variable "chat_gpt_model_version" {
  description = "Model version for ChatGPT"
  type        = string
  default     = "turbo-2024-04-09"
}

variable "chat_gpt_model_deployment_type" {
  description = "GPT model deployment type (Standard, ProvisionedManaged, GlobalStandard)"
  type        = string
  default     = "GlobalStandard"
}

variable "chat_gpt_model_capacity" {
  description = "Model capacity for ChatGPT"
  type        = number
  default     = 40
}

variable "embedding_deployment_name" {
  description = "Name of the embedding deployment"
  type        = string
  default     = "embedding"
}

variable "embedding_model_name" {
  description = "Model name for embeddings"
  type        = string
  default     = "text-embedding-ada-002"
}

variable "embedding_model_version" {
  description = "Model version for embeddings"
  type        = string
  default     = "2"
}

variable "embedding_model_capacity" {
  description = "Model capacity for embeddings"
  type        = number
  default     = 40
}

variable "embedding_deployment_type" {
  description = "Embeddings model deployment type (Standard, ProvisionedManaged)"
  type        = string
  default     = "Standard"
}

variable "embedding_vector_size" {
  description = "Vector embeddings size (1536 for ada-002, 3072 for text-embedding-3-large)"
  type        = number
  default     = 3072
}

variable "openai_api_version" {
  description = "Azure OpenAI API version"
  type        = string
  default     = "2024-10-21"
}

variable "chat_gpt_llm_monitoring" {
  description = "Enable LLM monitoring to generate conversation metrics"
  type        = bool
  default     = true
}

variable "doc_intelligence_api_version" {
  description = "Document Intelligence API version"
  type        = string
  default     = "2024-11-30"
}

# AI Search Configuration
variable "azure_search_sku" {
  description = "AI Search SKU"
  type        = string
  default     = "standard"
}

variable "search_semantic_search" {
  description = "Enable semantic search"
  type        = string
  default     = "free"
}

variable "search_analyzer_name" {
  description = "Analyzer language used by Azure Search (standard, en.microsoft, pt-Br.microsoft, es.microsoft)"
  type        = string
  default     = "standard"
}

variable "use_semantic_reranking" {
  description = "Use semantic reranking on top of search results"
  type        = bool
  default     = false
}

variable "search_index_name" {
  description = "Search index name"
  type        = string
  default     = "ragindex"
}

variable "search_api_version" {
  description = "Azure AI Search API version"
  type        = string
  default     = "2024-07-01"
}

variable "search_index_interval" {
  description = "Frequency of search reindexing (PT5M = 5min, PT1H = 1hour, P1D = 1day)"
  type        = string
  default     = "PT1H"
}

variable "search_use_managed_identity" {
  description = "Use Search Service Managed Identity to connect to data ingestion"
  type        = bool
  default     = false
}

variable "retrieval_approach" {
  description = "Retrieval approach: term, vector, hybrid, or oyd (on-your-data)"
  type        = string
  default     = "hybrid"
  validation {
    condition     = contains(["term", "vector", "hybrid", "oyd"], var.retrieval_approach)
    error_message = "Retrieval approach must be one of: term, vector, hybrid, oyd"
  }
}

# Storage Configuration
variable "azure_storage_container" {
  description = "Name of the storage container"
  type        = string
  default     = "documents"
}

variable "storage_images_container" {
  description = "Name of the storage images container"
  type        = string
  default     = "documents-images"
}

variable "storage_nl2sql_container" {
  description = "Name of the nl2sql storage container"
  type        = string
  default     = "nl2sql"
}

variable "storage_account_name" {
  description = "Custom storage account name (auto-generated if empty)"
  type        = string
  default     = ""
}

# Cosmos DB Configuration
variable "azure_cosmos_database_name" {
  description = "Name of the Cosmos DB database"
  type        = string
  default     = "conversations"
}

variable "azure_cosmos_container_name" {
  description = "Name of the Cosmos DB container"
  type        = string
  default     = "conversations"
}

variable "azure_cosmos_datasource_container_name" {
  description = "Name of the Cosmos DB datasources container"
  type        = string
  default     = "datasources"
}

# Function Apps Configuration
variable "orchestrator_function_name" {
  description = "Name of the orchestrator function app"
  type        = string
  default     = ""
}

variable "data_ingestion_function_name" {
  description = "Name of the data ingestion function app"
  type        = string
  default     = ""
}

variable "functions_runtime" {
  description = "Runtime for function apps"
  type        = string
  default     = "python"
}

variable "functions_runtime_version" {
  description = "Runtime version for function apps"
  type        = string
  default     = "3.11"
}

# App Service Configuration
variable "app_service_sku_name" {
  description = "SKU for App Service Plan"
  type        = string
  default     = "P1v3"
}

# Load Testing Configuration
variable "provision_load_testing" {
  description = "Enable Azure Load Testing resource"
  type        = bool
  default     = false
}

# VM Configuration
variable "deploy_vm" {
  description = "Deploy Data Science VM with Bastion"
  type        = bool
  default     = false
}

variable "vm_size" {
  description = "Size of the VM"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "vm_admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "vm_admin_password" {
  description = "Admin password for the VM"
  type        = string
  sensitive   = true
  default     = ""
}

# Document Processing Configuration
variable "chunk_num_tokens" {
  description = "Number of tokens per chunk"
  type        = number
  default     = 512
}

variable "chunk_min_size" {
  description = "Minimum size of chunks"
  type        = number
  default     = 256
}

variable "chunk_token_overlap" {
  description = "Token overlap between chunks"
  type        = number
  default     = 128
}

# Language and Speech Configuration
variable "orchestrator_messages_language" {
  description = "Language used when orchestrator sends error messages to the UX"
  type        = string
  default     = "en"
}

variable "speech_recognition_language" {
  description = "Language used for speech recognition in the frontend (e.g., en-US, pt-BR, es-ES)"
  type        = string
  default     = "en-US"
}

variable "speech_synthesis_language" {
  description = "Language used for speech synthesis in the frontend (e.g., en-US, pt-BR, es-ES)"
  type        = string
  default     = "en-US"
}

variable "speech_synthesis_voice_name" {
  description = "Voice used for speech synthesis (e.g., en-US-RyanMultilingualNeural, pt-BR-FranciscaNeural)"
  type        = string
  default     = "en-US-RyanMultilingualNeural"
}

variable "app_service_runtime_version" {
  description = "Python runtime version for App Service (3.10, 3.11, 3.12)"
  type        = string
  default     = "3.12"
}

# Reuse Existing Resources
variable "reuse_aoai" {
  description = "Reuse existing Azure OpenAI resource"
  type        = bool
  default     = false
}

variable "existing_aoai_resource_group" {
  description = "Resource group of existing Azure OpenAI"
  type        = string
  default     = ""
}

variable "existing_aoai_name" {
  description = "Name of existing Azure OpenAI"
  type        = string
  default     = ""
}

variable "reuse_search" {
  description = "Reuse existing AI Search resource"
  type        = bool
  default     = false
}

variable "existing_search_resource_group" {
  description = "Resource group of existing AI Search"
  type        = string
  default     = ""
}

variable "existing_search_name" {
  description = "Name of existing AI Search"
  type        = string
  default     = ""
}

variable "reuse_storage" {
  description = "Reuse existing Storage Account"
  type        = bool
  default     = false
}

variable "existing_storage_resource_group" {
  description = "Resource group of existing Storage Account"
  type        = string
  default     = ""
}

variable "existing_storage_name" {
  description = "Name of existing Storage Account"
  type        = string
  default     = ""
}

variable "reuse_cosmos" {
  description = "Reuse existing Cosmos DB"
  type        = bool
  default     = false
}

variable "existing_cosmos_resource_group" {
  description = "Resource group of existing Cosmos DB"
  type        = string
  default     = ""
}

variable "existing_cosmos_name" {
  description = "Name of existing Cosmos DB"
  type        = string
  default     = ""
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

variable "reuse_vnet" {
  description = "Reuse existing Virtual Network"
  type        = bool
  default     = false
}

variable "existing_vnet_resource_group" {
  description = "Resource group of existing VNet"
  type        = string
  default     = ""
}

variable "existing_vnet_name" {
  description = "Name of existing VNet"
  type        = string
  default     = ""
}

# Additional Reuse Options
variable "reuse_app_service_plan" {
  description = "Reuse existing App Service Plan"
  type        = bool
  default     = false
}

variable "existing_app_service_plan_resource_group" {
  description = "Resource group of existing App Service Plan"
  type        = string
  default     = ""
}

variable "existing_app_service_plan_name" {
  description = "Name of existing App Service Plan"
  type        = string
  default     = ""
}

variable "reuse_app_service" {
  description = "Reuse existing App Service"
  type        = bool
  default     = false
}

variable "existing_app_service_resource_group" {
  description = "Resource group of existing App Service"
  type        = string
  default     = ""
}

variable "existing_app_service_name" {
  description = "Name of existing App Service"
  type        = string
  default     = ""
}

variable "reuse_orchestrator_function" {
  description = "Reuse existing Orchestrator Function App"
  type        = bool
  default     = false
}

variable "existing_orchestrator_function_resource_group" {
  description = "Resource group of existing Orchestrator Function"
  type        = string
  default     = ""
}

variable "existing_orchestrator_function_name" {
  description = "Name of existing Orchestrator Function"
  type        = string
  default     = ""
}

variable "reuse_data_ingestion_function" {
  description = "Reuse existing Data Ingestion Function App"
  type        = bool
  default     = false
}

variable "existing_data_ingestion_function_resource_group" {
  description = "Resource group of existing Data Ingestion Function"
  type        = string
  default     = ""
}

variable "existing_data_ingestion_function_name" {
  description = "Name of existing Data Ingestion Function"
  type        = string
  default     = ""
}

variable "reuse_orchestrator_storage" {
  description = "Reuse existing Orchestrator Function Storage Account"
  type        = bool
  default     = false
}

variable "existing_orchestrator_storage_resource_group" {
  description = "Resource group of existing Orchestrator Storage"
  type        = string
  default     = ""
}

variable "existing_orchestrator_storage_name" {
  description = "Name of existing Orchestrator Storage"
  type        = string
  default     = ""
}

variable "reuse_data_ingestion_storage" {
  description = "Reuse existing Data Ingestion Function Storage Account"
  type        = bool
  default     = false
}

variable "existing_data_ingestion_storage_resource_group" {
  description = "Resource group of existing Data Ingestion Storage"
  type        = string
  default     = ""
}

variable "existing_data_ingestion_storage_name" {
  description = "Name of existing Data Ingestion Storage"
  type        = string
  default     = ""
}

variable "reuse_app_insights" {
  description = "Reuse existing Application Insights"
  type        = bool
  default     = false
}

variable "existing_app_insights_resource_group" {
  description = "Resource group of existing Application Insights"
  type        = string
  default     = ""
}

variable "existing_app_insights_name" {
  description = "Name of existing Application Insights"
  type        = string
  default     = ""
}

variable "reuse_log_analytics" {
  description = "Reuse existing Log Analytics Workspace"
  type        = bool
  default     = false
}

variable "existing_log_analytics_resource_id" {
  description = "Resource ID of existing Log Analytics Workspace"
  type        = string
  default     = ""
}

variable "reuse_ai_services" {
  description = "Reuse existing AI Services (multi-service account)"
  type        = bool
  default     = false
}

variable "existing_ai_services_resource_group" {
  description = "Resource group of existing AI Services"
  type        = string
  default     = ""
}

variable "existing_ai_services_name" {
  description = "Name of existing AI Services"
  type        = string
  default     = ""
}

# Additional Resource Names
variable "key_vault_name" {
  description = "Custom Key Vault name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "openai_service_name" {
  description = "Custom Azure OpenAI service name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "ai_services_name" {
  description = "Custom AI Services multi-service name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "search_service_name" {
  description = "Custom AI Search service name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "cosmos_account_name" {
  description = "Custom Cosmos DB account name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "app_service_name" {
  description = "Custom App Service name (auto-generated if empty)"
  type        = string
  default     = ""
}

variable "app_service_plan_name" {
  description = "Custom App Service Plan name (auto-generated if empty)"
  type        = string
  default     = ""
}

