# ========================================
# BASIC CONFIGURATION
# ========================================

variable "resource_group_name" {
  description = "Name of the existing resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the resources"
  type        = string
  default     = "eastus"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# ========================================
# RBAC CONFIGURATION
# ========================================

variable "principal_id" {
  description = "Principal ID of the user/service principal for Key Vault access"
  type        = string
}

# ========================================
# LOG ANALYTICS WORKSPACE CONFIGURATION
# ========================================

variable "log_analytics_workspace_id" {
  description = "Existing Log Analytics Workspace ID (optional). If not provided, a new workspace will be created."
  type        = string
  default     = ""
}

# ========================================
# EXISTING RESOURCES
# ========================================

variable "app_service_plan_name" {
  description = "Name of the existing App Service Plan"
  type        = string
}

variable "key_vault_name" {
  description = "Name for the new Key Vault (will be created)"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]{3,24}$", var.key_vault_name))
    error_message = "Key Vault name must be 3-24 characters, alphanumeric and hyphens only."
  }
}

variable "storage_account_name" {
  description = "Name of the existing Storage Account (for documents)"
  type        = string
}

variable "cosmos_account_name" {
  description = "Name of the existing Cosmos DB account"
  type        = string
}

variable "search_service_name" {
  description = "Name of the existing Azure AI Search service"
  type        = string
}

variable "openai_service_name" {
  description = "Name of the existing Azure OpenAI service"
  type        = string
}

variable "ai_services_name" {
  description = "Name of the existing Azure AI Services (for Document Intelligence)"
  type        = string
}

# ========================================
# NEW FUNCTION APPS CONFIGURATION
# ========================================

variable "orchestrator_function_name" {
  description = "Name for the new Orchestrator Function App"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{2,60}$", var.orchestrator_function_name))
    error_message = "Function app name must be 2-60 characters, lowercase alphanumeric and hyphens only."
  }
}

variable "ingestion_function_name" {
  description = "Name for the new Data Ingestion Function App"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{2,60}$", var.ingestion_function_name))
    error_message = "Function app name must be 2-60 characters, lowercase alphanumeric and hyphens only."
  }
}

variable "orchestrator_storage_name" {
  description = "Name for the Orchestrator Function's storage account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.orchestrator_storage_name))
    error_message = "Storage account name must be 3-24 characters, lowercase alphanumeric only."
  }
}

variable "ingestion_storage_name" {
  description = "Name for the Data Ingestion Function's storage account"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.ingestion_storage_name))
    error_message = "Storage account name must be 3-24 characters, lowercase alphanumeric only."
  }
}

# ========================================
# RUNTIME CONFIGURATION
# ========================================

variable "python_version" {
  description = "Python version for the function apps"
  type        = string
  default     = "3.11"

  validation {
    condition     = contains(["3.8", "3.9", "3.10", "3.11", "3.12"], var.python_version)
    error_message = "Python version must be one of: 3.8, 3.9, 3.10, 3.11, 3.12"
  }
}

# ========================================
# ORCHESTRATOR SPECIFIC CONFIGURATION
# ========================================

variable "orchestrator_api_prefix" {
  description = "API prefix for orchestrator"
  type        = string
  default     = "/api"
}

variable "orchestrator_api_title" {
  description = "API title for orchestrator"
  type        = string
  default     = "Yamaha Search API"
}

variable "orchestrator_api_version" {
  description = "API version for orchestrator"
  type        = string
  default     = "1.0.1"
}

variable "orchestrator_cors_origins" {
  description = "CORS origins for orchestrator"
  type        = string
  default     = "*"
}

variable "orchestrator_enable_cors" {
  description = "Enable CORS for orchestrator"
  type        = string
  default     = "true"
}

variable "orchestrator_enable_history" {
  description = "Enable chat history for orchestrator"
  type        = string
  default     = "true"
}

variable "orchestrator_cosmos_history_collection" {
  description = "Cosmos DB collection name for chat history"
  type        = string
  default     = "ChatHistory"
}

variable "orchestrator_cosmos_history_database" {
  description = "Cosmos DB database name for chat history"
  type        = string
  default     = "YamahaSearchAPI"
}

variable "orchestrator_default_top_k" {
  description = "Default top K results for search"
  type        = string
  default     = "5"
}

variable "orchestrator_max_top_k" {
  description = "Maximum top K results for search"
  type        = string
  default     = "20"
}

variable "orchestrator_search_score_threshold" {
  description = "Search score threshold"
  type        = string
  default     = "0.7"
}

variable "orchestrator_temperature" {
  description = "Temperature for LLM responses"
  type        = string
  default     = "0.7"
}

variable "orchestrator_max_tokens_response" {
  description = "Maximum tokens for response"
  type        = string
  default     = "1000"
}

variable "orchestrator_max_history_messages" {
  description = "Maximum history messages to keep"
  type        = string
  default     = "10"
}

variable "orchestrator_log_level" {
  description = "Log level for orchestrator"
  type        = string
  default     = "INFO"
}

variable "orchestrator_websites_port" {
  description = "Port for orchestrator web app"
  type        = string
  default     = "8000"
}

variable "orchestrator_http_logging_retention_days" {
  description = "HTTP logging retention days"
  type        = string
  default     = "3"
}

variable "orchestrator_container_start_time_limit" {
  description = "Container start time limit in seconds"
  type        = string
  default     = "600"
}

variable "orchestrator_use_keyvault" {
  description = "Use Key Vault for secrets"
  type        = string
  default     = "true"
}

variable "orchestrator_use_managed_identity" {
  description = "Use managed identity for authentication"
  type        = string
  default     = "true"
}

variable "orchestrator_environment" {
  description = "Environment name"
  type        = string
  default     = "azure"
}

variable "orchestrator_enable_app_service_storage" {
  description = "Enable app service storage"
  type        = string
  default     = "false"
}

variable "orchestrator_xdg_cache_home" {
  description = "XDG cache home directory"
  type        = string
  default     = "/tmp/.cache"
}

# ========================================
# AZURE OPENAI CONFIGURATION
# ========================================

variable "openai_api_version" {
  description = "Azure OpenAI API version"
  type        = string
  default     = "2024-08-01-preview"
}

variable "chat_deployment_name" {
  description = "Azure OpenAI chat model deployment name"
  type        = string
  default     = "chat"
}

variable "embedding_deployment_name" {
  description = "Azure OpenAI embedding model deployment name"
  type        = string
  default     = "text-embedding"
}

# ========================================
# COSMOS DB CONFIGURATION - INGESTION
# ========================================

variable "cosmos_ingestion_database_name" {
  description = "Cosmos DB database name for ingestion"
  type        = string
  default     = "YamahaIndexing"
}

variable "cosmos_ingestion_collection_name" {
  description = "Cosmos DB collection name for ingestion jobs"
  type        = string
  default     = "ProcessingJobs"
}

# ========================================
# AZURE AI SEARCH CONFIGURATION
# ========================================

variable "search_index_name" {
  description = "Azure AI Search index name"
  type        = string
  default     = "yamaha-manuals-index"
}

variable "search_index_suffix" {
  description = "Azure AI Search index suffix"
  type        = string
  default     = ""
}

# ========================================
# IMAGE PROCESSING CONFIGURATION
# ========================================

variable "image_container_name" {
  description = "Container name for images"
  type        = string
  default     = "aicoe-images"
}

variable "image_storage_format" {
  description = "Image storage format"
  type        = string
  default     = "JPEG"
}

variable "image_jpeg_quality" {
  description = "JPEG quality for image compression"
  type        = number
  default     = 60
}

variable "image_max_dimension" {
  description = "Maximum dimension for images"
  type        = number
  default     = 800
}

# ========================================
# PROCESSING QUEUE CONFIGURATION
# ========================================

variable "processing_queue_name" {
  description = "Queue name for document processing"
  type        = string
  default     = "ingest-aicoe-processing"
}

# ========================================
# APPLICATION CONFIGURATION
# ========================================

variable "ingestion_app_version" {
  description = "Application version for ingestion function"
  type        = string
  default     = "1.0.0"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

# ========================================
# FEATURE FLAGS
# ========================================

variable "enable_auto_indexing" {
  description = "Enable automatic indexing"
  type        = bool
  default     = true
}

variable "enable_image_extraction" {
  description = "Enable image extraction"
  type        = bool
  default     = true
}

variable "enable_vector_search" {
  description = "Enable vector search"
  type        = bool
  default     = true
}

variable "enable_telemetry" {
  description = "Enable telemetry"
  type        = bool
  default     = true
}

variable "warn_on_missing_metadata" {
  description = "Warn on missing metadata"
  type        = bool
  default     = true
}

# ========================================
# RETRY CONFIGURATION
# ========================================

variable "max_retry_attempts" {
  description = "Maximum retry attempts"
  type        = number
  default     = 3
}

variable "retry_delay_seconds" {
  description = "Delay between retry attempts in seconds"
  type        = number
  default     = 5
}

# ========================================
# CHUNKING CONFIGURATION
# ========================================

variable "chunk_num_tokens" {
  description = "Number of tokens per chunk"
  type        = number
  default     = 512
}

variable "chunk_min_size" {
  description = "Minimum chunk size"
  type        = number
  default     = 256
}

variable "chunk_token_overlap" {
  description = "Token overlap between chunks"
  type        = number
  default     = 128
}

# ========================================
# NETWORK CONFIGURATION
# ========================================

variable "enable_vnet_integration" {
  description = "Enable VNet integration for the function apps"
  type        = bool
  default     = false
}

variable "vnet_subnet_id" {
  description = "Subnet ID for VNet integration"
  type        = string
  default     = null
}

# ========================================
# STORAGE CONTAINERS
# ========================================

variable "storage_containers" {
  description = "List of storage containers for document processing"
  type        = list(string)
  default     = ["marine-service-manual", "marine-user-manual"]
}
