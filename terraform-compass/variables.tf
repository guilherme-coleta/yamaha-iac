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
# EXISTING RESOURCES
# ========================================

variable "app_service_plan_name" {
  description = "Name of the existing App Service Plan"
  type        = string
}

variable "key_vault_name" {
  description = "Name of the existing Key Vault"
  type        = string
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
    condition     = contains(["3.8", "3.9", "3.10", "3.11"], var.python_version)
    error_message = "Python version must be one of: 3.8, 3.9, 3.10, 3.11"
  }
}

# ========================================
# MONITORING CONFIGURATION
# ========================================

variable "app_insights_connection_string" {
  description = "Application Insights connection string"
  type        = string
  sensitive   = true
}

variable "app_insights_instrumentation_key" {
  description = "Application Insights instrumentation key"
  type        = string
  sensitive   = true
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
  default     = "gpt-4o"
}

variable "embedding_deployment_name" {
  description = "Azure OpenAI embedding model deployment name"
  type        = string
  default     = "text-embedding-3-large"
}

# ========================================
# STORAGE CONFIGURATION
# ========================================

variable "storage_container_name" {
  description = "Storage container name for documents"
  type        = string
  default     = "documents"
}

# ========================================
# COSMOS DB CONFIGURATION
# ========================================

variable "cosmos_database_name" {
  description = "Cosmos DB database name"
  type        = string
  default     = "conversations"
}

variable "cosmos_conversations_container" {
  description = "Cosmos DB container for conversations"
  type        = string
  default     = "conversations"
}

variable "cosmos_datasources_container" {
  description = "Cosmos DB container for datasources"
  type        = string
  default     = "datasources"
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
