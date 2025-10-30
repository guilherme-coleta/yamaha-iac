# Azure Functions - Complete Module
# Creates two Azure Functions (Orchestrator + Data Ingestion) with RBAC

terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Get current client config
data "azurerm_client_config" "current" {}

# Data sources for existing resources
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

data "azurerm_service_plan" "main" {
  name                = var.app_service_plan_name
  resource_group_name = var.resource_group_name
}

data "azurerm_key_vault" "main" {
  name                = var.key_vault_name
  resource_group_name = var.resource_group_name
}

data "azurerm_storage_account" "main" {
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
}

data "azurerm_cosmosdb_account" "main" {
  name                = var.cosmos_account_name
  resource_group_name = var.resource_group_name
}

data "azurerm_search_service" "main" {
  name                = var.search_service_name
  resource_group_name = var.resource_group_name
}

data "azurerm_cognitive_account" "openai" {
  name                = var.openai_service_name
  resource_group_name = var.resource_group_name
}

# ========================================
# STORAGE ACCOUNTS FOR FUNCTIONS
# ========================================

resource "azurerm_storage_account" "orchestrator" {
  name                     = var.orchestrator_storage_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

resource "azurerm_storage_account" "ingestion" {
  name                     = var.ingestion_storage_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

# ========================================
# ORCHESTRATOR FUNCTION APP
# ========================================

resource "azurerm_linux_function_app" "orchestrator" {
  name                       = var.orchestrator_function_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = data.azurerm_service_plan.main.id
  storage_account_name       = azurerm_storage_account.orchestrator.name
  storage_account_access_key = azurerm_storage_account.orchestrator.primary_access_key

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = var.python_version
    }

    cors {
      allowed_origins = ["*"]
    }

    dynamic "ip_restriction" {
      for_each = var.enable_vnet_integration && var.vnet_subnet_id != null ? [1] : []
      content {
        action                    = "Allow"
        virtual_network_subnet_id = var.vnet_subnet_id
        priority                  = 100
        name                      = "AllowVNet"
      }
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_instrumentation_key
    AZURE_OPENAI_ENDPOINT                 = data.azurerm_cognitive_account.openai.endpoint
    AZURE_OPENAI_API_VERSION              = var.openai_api_version
    AZURE_OPENAI_CHAT_DEPLOYMENT          = var.chat_deployment_name
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT     = var.embedding_deployment_name
    AZURE_SEARCH_ENDPOINT                 = "https://${data.azurerm_search_service.main.name}.search.windows.net"
    AZURE_STORAGE_ACCOUNT                 = data.azurerm_storage_account.main.name
    AZURE_STORAGE_CONTAINER               = var.storage_container_name
    AZURE_COSMOSDB_ENDPOINT               = data.azurerm_cosmosdb_account.main.endpoint
    AZURE_COSMOSDB_DATABASE               = var.cosmos_database_name
    AZURE_COSMOSDB_CONTAINER              = var.cosmos_conversations_container
    AZURE_KEY_VAULT_ENDPOINT              = data.azurerm_key_vault.main.vault_uri
    FUNCTIONS_WORKER_RUNTIME              = "python"
    CHUNK_NUM_TOKENS                      = tostring(var.chunk_num_tokens)
    CHUNK_MIN_SIZE                        = tostring(var.chunk_min_size)
    CHUNK_TOKEN_OVERLAP                   = tostring(var.chunk_token_overlap)
  }

  virtual_network_subnet_id = var.enable_vnet_integration ? var.vnet_subnet_id : null

  tags = var.tags
}

# ========================================
# DATA INGESTION FUNCTION APP
# ========================================

resource "azurerm_linux_function_app" "ingestion" {
  name                       = var.ingestion_function_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = data.azurerm_service_plan.main.id
  storage_account_name       = azurerm_storage_account.ingestion.name
  storage_account_access_key = azurerm_storage_account.ingestion.primary_access_key

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = var.python_version
    }

    dynamic "ip_restriction" {
      for_each = var.enable_vnet_integration && var.vnet_subnet_id != null ? [1] : []
      content {
        action                    = "Allow"
        virtual_network_subnet_id = var.vnet_subnet_id
        priority                  = 100
        name                      = "AllowVNet"
      }
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_instrumentation_key
    AZURE_OPENAI_ENDPOINT                 = data.azurerm_cognitive_account.openai.endpoint
    AZURE_OPENAI_API_VERSION              = var.openai_api_version
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT     = var.embedding_deployment_name
    AZURE_SEARCH_ENDPOINT                 = "https://${data.azurerm_search_service.main.name}.search.windows.net"
    AZURE_STORAGE_ACCOUNT                 = data.azurerm_storage_account.main.name
    AZURE_STORAGE_CONTAINER               = var.storage_container_name
    AZURE_COSMOSDB_ENDPOINT               = data.azurerm_cosmosdb_account.main.endpoint
    AZURE_COSMOSDB_DATABASE               = var.cosmos_database_name
    AZURE_COSMOSDB_CONTAINER              = var.cosmos_datasources_container
    AZURE_KEY_VAULT_ENDPOINT              = data.azurerm_key_vault.main.vault_uri
    FUNCTIONS_WORKER_RUNTIME              = "python"
    CHUNK_NUM_TOKENS                      = tostring(var.chunk_num_tokens)
    CHUNK_MIN_SIZE                        = tostring(var.chunk_min_size)
    CHUNK_TOKEN_OVERLAP                   = tostring(var.chunk_token_overlap)
  }

  virtual_network_subnet_id = var.enable_vnet_integration ? var.vnet_subnet_id : null

  tags = var.tags
}

# ========================================
# RBAC - ORCHESTRATOR FUNCTION
# ========================================

# Orchestrator - OpenAI Access
resource "azurerm_role_assignment" "orchestrator_openai" {
  scope                = data.azurerm_cognitive_account.openai.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

# Orchestrator - Search Reader Access
resource "azurerm_role_assignment" "orchestrator_search" {
  scope                = data.azurerm_search_service.main.id
  role_definition_name = "Search Index Data Reader"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

# Orchestrator - Storage Blob Reader Access
resource "azurerm_role_assignment" "orchestrator_storage" {
  scope                = data.azurerm_storage_account.main.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

# Orchestrator - Cosmos DB Access
resource "azurerm_role_assignment" "orchestrator_cosmos" {
  scope                = data.azurerm_cosmosdb_account.main.id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

# Orchestrator - Key Vault Access
resource "azurerm_key_vault_access_policy" "orchestrator" {
  key_vault_id = data.azurerm_key_vault.main.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_function_app.orchestrator.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# ========================================
# RBAC - DATA INGESTION FUNCTION
# ========================================

# Ingestion - OpenAI Access
resource "azurerm_role_assignment" "ingestion_openai" {
  scope                = data.azurerm_cognitive_account.openai.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Search Contributor Access
resource "azurerm_role_assignment" "ingestion_search" {
  scope                = data.azurerm_search_service.main.id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Storage Blob Contributor Access
resource "azurerm_role_assignment" "ingestion_storage" {
  scope                = data.azurerm_storage_account.main.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Cosmos DB Access
resource "azurerm_role_assignment" "ingestion_cosmos" {
  scope                = data.azurerm_cosmosdb_account.main.id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Key Vault Access
resource "azurerm_key_vault_access_policy" "ingestion" {
  key_vault_id = data.azurerm_key_vault.main.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_function_app.ingestion.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}
