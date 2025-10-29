# Storage Accounts for Functions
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

# App Service Plan
resource "azurerm_service_plan" "main" {
  name                = var.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.app_service_plan_sku
  tags                = var.tags
}

# Orchestrator Function App
resource "azurerm_linux_function_app" "orchestrator" {
  name                       = var.orchestrator_function_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = azurerm_service_plan.main.id
  storage_account_name       = azurerm_storage_account.orchestrator.name
  storage_account_access_key = azurerm_storage_account.orchestrator.primary_access_key

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = var.functions_runtime_version
    }

    cors {
      allowed_origins = ["*"]
    }

    dynamic "ip_restriction" {
      for_each = var.network_isolation ? [1] : []
      content {
        action                    = "Allow"
        virtual_network_subnet_id = var.app_integration_subnet_id
        priority                  = 100
        name                      = "AllowVNet"
      }
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_instrumentation_key
    AZURE_OPENAI_ENDPOINT                 = var.openai_endpoint
    AZURE_OPENAI_API_VERSION              = var.openai_api_version
    AZURE_OPENAI_CHAT_DEPLOYMENT          = var.chat_gpt_deployment_name
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT     = var.embedding_deployment_name
    AZURE_SEARCH_ENDPOINT                 = var.search_endpoint
    AZURE_STORAGE_ACCOUNT                 = var.storage_account_name
    AZURE_STORAGE_CONTAINER               = "documents"
    AZURE_COSMOSDB_ENDPOINT               = var.cosmos_endpoint
    AZURE_COSMOSDB_DATABASE               = var.cosmos_database_name
    AZURE_COSMOSDB_CONTAINER              = "conversations"
    AZURE_KEY_VAULT_ENDPOINT              = var.key_vault_uri
    FUNCTIONS_WORKER_RUNTIME              = var.functions_runtime
    CHUNK_NUM_TOKENS                      = tostring(var.chunk_num_tokens)
    CHUNK_MIN_SIZE                        = tostring(var.chunk_min_size)
    CHUNK_TOKEN_OVERLAP                   = tostring(var.chunk_token_overlap)
  }

  virtual_network_subnet_id = var.network_isolation ? var.app_integration_subnet_id : null

  tags = var.tags
}

# Data Ingestion Function App
resource "azurerm_linux_function_app" "data_ingestion" {
  name                       = var.data_ingestion_function_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  service_plan_id            = azurerm_service_plan.main.id
  storage_account_name       = azurerm_storage_account.ingestion.name
  storage_account_access_key = azurerm_storage_account.ingestion.primary_access_key

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      python_version = var.functions_runtime_version
    }

    dynamic "ip_restriction" {
      for_each = var.network_isolation ? [1] : []
      content {
        action                    = "Allow"
        virtual_network_subnet_id = var.app_integration_subnet_id
        priority                  = 100
        name                      = "AllowVNet"
      }
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_instrumentation_key
    AZURE_OPENAI_ENDPOINT                 = var.openai_endpoint
    AZURE_OPENAI_API_VERSION              = var.openai_api_version
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT     = var.embedding_deployment_name
    AZURE_SEARCH_ENDPOINT                 = var.search_endpoint
    AZURE_STORAGE_ACCOUNT                 = var.storage_account_name
    AZURE_STORAGE_CONTAINER               = "documents"
    AZURE_COSMOSDB_ENDPOINT               = var.cosmos_endpoint
    AZURE_COSMOSDB_DATABASE               = var.cosmos_database_name
    AZURE_COSMOSDB_CONTAINER              = "datasources"
    AZURE_KEY_VAULT_ENDPOINT              = var.key_vault_uri
    FUNCTIONS_WORKER_RUNTIME              = var.functions_runtime
    CHUNK_NUM_TOKENS                      = tostring(var.chunk_num_tokens)
    CHUNK_MIN_SIZE                        = tostring(var.chunk_min_size)
    CHUNK_TOKEN_OVERLAP                   = tostring(var.chunk_token_overlap)
  }

  virtual_network_subnet_id = var.network_isolation ? var.app_integration_subnet_id : null

  tags = var.tags
}

# Web App (Frontend)
resource "azurerm_linux_web_app" "main" {
  name                = var.app_service_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.main.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      node_version = "18-lts"
    }

    dynamic "ip_restriction" {
      for_each = var.network_isolation ? [1] : []
      content {
        action                    = "Allow"
        virtual_network_subnet_id = var.app_service_subnet_id
        priority                  = 100
        name                      = "AllowVNet"
      }
    }
  }

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = var.app_insights_instrumentation_key
    ORCHESTRATOR_ENDPOINT                 = "https://${azurerm_linux_function_app.orchestrator.default_hostname}"
    AZURE_KEY_VAULT_ENDPOINT              = var.key_vault_uri
  }

  virtual_network_subnet_id = var.network_isolation ? var.app_service_subnet_id : null

  tags = var.tags
}
