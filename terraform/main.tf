# Azure Functions - Complete Module
# Creates two Azure Functions (Orchestrator + Data Ingestion) with RBAC
# Provider configuration is in versions.tf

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

data "azurerm_cognitive_account" "ai_services" {
  name                = var.ai_services_name
  resource_group_name = var.resource_group_name
}

# ========================================
# LOG ANALYTICS WORKSPACE
# ========================================
# Only create a new workspace if one is not provided
# This follows the same logic as the Bicep implementation

resource "azurerm_log_analytics_workspace" "functions" {
  count = var.log_analytics_workspace_id == "" ? 1 : 0

  name                = "law-aicoe-functions"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

# Reference to existing workspace (if provided)
data "azurerm_log_analytics_workspace" "existing" {
  count = var.log_analytics_workspace_id != "" ? 1 : 0

  name                = split("/", var.log_analytics_workspace_id)[8]
  resource_group_name = var.resource_group_name
}

# ========================================
# APPLICATION INSIGHTS
# ========================================

resource "azurerm_application_insights" "functions" {
  name                = "appins-aicoe-functions"
  location            = var.location
  resource_group_name = var.resource_group_name
  application_type    = "web"
  workspace_id        = var.log_analytics_workspace_id != "" ? data.azurerm_log_analytics_workspace.existing[0].id : azurerm_log_analytics_workspace.functions[0].id

  tags = var.tags
}

# ========================================
# KEY VAULT FOR FUNCTIONS
# ========================================

resource "azurerm_key_vault" "functions" {
  name                       = var.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7 # Cannot be changed once set
  purge_protection_enabled   = true

  enable_rbac_authorization = false

  network_acls {
    bypass         = "AzureServices"
    default_action = "Allow"
  }

  tags = var.tags
}

# Key Vault Access Policy for Deployment User (from current client)
resource "azurerm_key_vault_access_policy" "deployment_user_current" {
  key_vault_id = azurerm_key_vault.functions.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Purge",
    "Recover"
  ]

  certificate_permissions = [
    "Get",
    "List",
    "Create",
    "Update",
    "Delete",
    "Purge"
  ]

  key_permissions = [
    "Get",
    "List",
    "Create",
    "Update",
    "Delete",
    "Purge"
  ]
}

# Note: Principal user access policy already exists - managed outside Terraform

# ========================================
# KEY VAULT SECRETS
# Note: Secrets are managed manually, not created by Terraform
# Required secrets:
# - blob-storage-connection-string
# - cosmos-db-connection-string
# - queue-connection-string
# ========================================

# ========================================
# STORAGE ACCOUNTS FOR FUNCTIONS
# ========================================
# Note: shared_access_key_enabled is kept true for now to avoid Terraform provider issues
# The Functions will use Managed Identity for authentication

resource "azurerm_storage_account" "orchestrator" {
  name                      = var.orchestrator_storage_name
  resource_group_name       = var.resource_group_name
  location                  = var.location
  account_tier              = "Standard"
  account_replication_type  = "LRS"
  shared_access_key_enabled = true # Keep enabled to avoid provider refresh issues

  tags = var.tags
}

resource "azurerm_storage_account" "ingestion" {
  name                      = var.ingestion_storage_name
  resource_group_name       = var.resource_group_name
  location                  = var.location
  account_tier              = "Standard"
  account_replication_type  = "LRS"
  shared_access_key_enabled = true # Keep enabled to avoid provider refresh issues

  tags = var.tags
}

# ========================================
# ORCHESTRATOR FUNCTION APP
# ========================================

resource "azurerm_linux_function_app" "orchestrator" {
  name                          = var.orchestrator_function_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  service_plan_id               = data.azurerm_service_plan.main.id
  storage_account_name          = azurerm_storage_account.orchestrator.name
  storage_uses_managed_identity = true

  ftp_publish_basic_authentication_enabled       = true
  webdeploy_publish_basic_authentication_enabled = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true

    application_stack {
      python_version = var.python_version
    }

    cors {
      allowed_origins = ["https://portal.azure.com", "https://ms.portal.azure.com", "*"]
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
    # Functions Runtime
    FUNCTIONS_EXTENSION_VERSION    = "~4"
    FUNCTIONS_WORKER_RUNTIME       = "python"
    BUILD_FLAGS                    = "UseExpressBuild"
    ENABLE_ORYX_BUILD              = "true"
    SCM_DO_BUILD_DURING_DEPLOYMENT = "1"

    # Monitoring
    APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.functions.connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = azurerm_application_insights.functions.instrumentation_key
    WEBSITE_HTTPLOGGING_RETENTION_DAYS    = var.orchestrator_http_logging_retention_days

    # API Configuration
    API_PREFIX           = var.orchestrator_api_prefix
    API_TITLE            = var.orchestrator_api_title
    API_VERSION          = var.orchestrator_api_version
    APP_SERVICE_BASE_URL = "https://${var.orchestrator_function_name}.azurewebsites.net"
    ENVIRONMENT          = var.orchestrator_environment
    LOG_LEVEL            = var.orchestrator_log_level

    # Azure OpenAI (using Managed Identity)
    AZURE_OPENAI_ENDPOINT             = data.azurerm_cognitive_account.openai.endpoint
    AZURE_OPENAI_API_VERSION          = var.openai_api_version
    AZURE_OPENAI_CHAT_DEPLOYMENT      = var.chat_deployment_name
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT = var.embedding_deployment_name
    EMBEDDING_DIMENSIONS              = "3072"

    # Azure AI Search (using Managed Identity)
    AZURE_SEARCH_ENDPOINT     = "https://${data.azurerm_search_service.main.name}.search.windows.net"
    AZURE_SEARCH_INDEX_SUFFIX = ""

    # Storage (using Managed Identity for AzureWebJobsStorage)
    # Note: WEBSITE_CONTENTAZUREFILECONNECTIONSTRING kept with access key for compatibility
    AZURE_STORAGE_CONNECTION_STRING          = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/blob-storage-connection-string/)"
    AZURE_STORAGE_CONTAINER_NAME             = var.image_container_name
    AzureWebJobsStorage__accountName         = azurerm_storage_account.orchestrator.name
    AzureWebJobsStorage__credential          = "managedidentity"
    WEBSITE_CONTENTAZUREFILECONNECTIONSTRING = "DefaultEndpointsProtocol=https;AccountName=${azurerm_storage_account.orchestrator.name};AccountKey=${azurerm_storage_account.orchestrator.primary_access_key};EndpointSuffix=core.windows.net"
    WEBSITE_CONTENTSHARE                     = "${var.orchestrator_function_name}-content"

    # Cosmos DB
    COSMOS_DB_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/cosmos-db-connection-string/)"
    COSMOS_DB_DATABASE_NAME     = var.orchestrator_cosmos_history_database
    COSMOS_DB_COLLECTION_NAME   = var.orchestrator_cosmos_history_collection

    # Key Vault
    AZURE_KEYVAULT_URL   = azurerm_key_vault.functions.vault_uri
    USE_KEYVAULT         = var.orchestrator_use_keyvault
    USE_MANAGED_IDENTITY = var.orchestrator_use_managed_identity

    # Search Configuration
    DEFAULT_TOP_K          = var.orchestrator_default_top_k
    MAX_TOP_K              = var.orchestrator_max_top_k
    SEARCH_SCORE_THRESHOLD = var.orchestrator_search_score_threshold

    # LLM Configuration
    TEMPERATURE         = var.orchestrator_temperature
    MAX_TOKENS_RESPONSE = var.orchestrator_max_tokens_response

    # History Configuration
    ENABLE_HISTORY       = var.orchestrator_enable_history
    MAX_HISTORY_MESSAGES = var.orchestrator_max_history_messages

    # CORS Configuration
    ENABLE_CORS  = var.orchestrator_enable_cors
    CORS_ORIGINS = var.orchestrator_cors_origins

    # Container Configuration
    WEBSITES_PORT                       = var.orchestrator_websites_port
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = var.orchestrator_enable_app_service_storage
    WEBSITES_CONTAINER_START_TIME_LIMIT = var.orchestrator_container_start_time_limit
    XDG_CACHE_HOME                      = var.orchestrator_xdg_cache_home

    # Build Configuration
    SCM_DO_BUILD_DURING_DEPLOYMENT = "false"
    ENABLE_ORYX_BUILD              = "false"
    WEBSITE_RUN_FROM_PACKAGE       = "1"
  }

  virtual_network_subnet_id = var.enable_vnet_integration ? var.vnet_subnet_id : null

  tags = var.tags
}

# ========================================
# DATA INGESTION FUNCTION APP
# ========================================

resource "azurerm_linux_function_app" "ingestion" {
  name                          = var.ingestion_function_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  service_plan_id               = data.azurerm_service_plan.main.id
  storage_account_name          = azurerm_storage_account.ingestion.name
  storage_uses_managed_identity = true

  ftp_publish_basic_authentication_enabled       = true
  webdeploy_publish_basic_authentication_enabled = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true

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
    # Application Information
    APP_NAME    = var.ingestion_function_name
    APP_VERSION = var.ingestion_app_version
    ENVIRONMENT = var.environment

    # Application Insights
    APPLICATIONINSIGHTS_CONNECTION_STRING   = azurerm_application_insights.functions.connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY          = azurerm_application_insights.functions.instrumentation_key
    APPLICATIONINSIGHTS_ENABLE_LIVE_METRICS = "true"

    # Azure OpenAI
    AZURE_OPENAI_ENDPOINT             = data.azurerm_cognitive_account.openai.endpoint
    AZURE_OPENAI_API_VERSION          = var.openai_api_version
    AZURE_OPENAI_EMBEDDING_DEPLOYMENT = "text-embedding"
    EMBEDDING_DIMENSIONS              = "3072"
    AZURE_OPENAI_USE_MANAGED_IDENTITY = "true"

    # Azure AI Search
    AZURE_SEARCH_ENDPOINT             = "https://${data.azurerm_search_service.main.name}.search.windows.net"
    AZURE_SEARCH_INDEX_NAME           = var.search_index_name
    AZURE_SEARCH_INDEX_SUFFIX         = var.search_index_suffix
    AZURE_SEARCH_USE_MANAGED_IDENTITY = "true"

    # Azure Document Intelligence (using AI Services multi-service with Managed Identity)
    AZURE_DOCUMENT_INTELLIGENCE_ENDPOINT             = data.azurerm_cognitive_account.ai_services.endpoint
    AZURE_DOCUMENT_INTELLIGENCE_USE_MANAGED_IDENTITY = "true"
    DOCINT_API_VERSION                               = "2024-11-30"

    # Azure Storage (using Managed Identity)
    AzureWebJobsDashboard__accountName = azurerm_storage_account.ingestion.name
    AzureWebJobsStorage__accountName   = azurerm_storage_account.ingestion.name
    AzureWebJobsStorage__credential    = "managedidentity"
    BLOB_STORAGE_CONNECTION_STRING     = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/blob-storage-connection-string/)"
    BLOB_TRIGGER_CONNECTION            = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/blob-storage-connection-string/)"
    QUEUE_CONNECTION_STRING            = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/queue-connection-string/)"

    # Cosmos DB
    COSMOS_DB_CONNECTION_STRING = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.functions.vault_uri}secrets/cosmos-db-connection-string/)"
    COSMOS_DB_DATABASE_NAME     = var.cosmos_ingestion_database_name
    COSMOS_DB_COLLECTION_NAME   = var.cosmos_ingestion_collection_name

    # Key Vault
    AZURE_KEY_VAULT_URL = azurerm_key_vault.functions.vault_uri
    USE_KEY_VAULT       = "true"

    # Functions Configuration
    FUNCTIONS_EXTENSION_VERSION     = "~4"
    FUNCTIONS_WORKER_RUNTIME        = "python"
    AzureWebJobsFeatureFlags        = "EnableWorkerIndexing"
    PYTHON_ENABLE_WORKER_EXTENSIONS = "1"

    # Queue Configuration
    PROCESSING_QUEUE_NAME = var.processing_queue_name

    # Image Processing
    IMAGE_CONTAINER_NAME = var.image_container_name
    IMAGE_STORAGE_FORMAT = var.image_storage_format
    IMAGE_JPEG_QUALITY   = tostring(var.image_jpeg_quality)
    IMAGE_MAX_DIMENSION  = tostring(var.image_max_dimension)

    # Feature Flags
    ENABLE_AUTO_INDEXING     = tostring(var.enable_auto_indexing)
    ENABLE_IMAGE_EXTRACTION  = tostring(var.enable_image_extraction)
    ENABLE_VECTOR_SEARCH     = tostring(var.enable_vector_search)
    ENABLE_TELEMETRY         = tostring(var.enable_telemetry)
    WARN_ON_MISSING_METADATA = tostring(var.warn_on_missing_metadata)

    # Retry Configuration
    MAX_RETRY_ATTEMPTS  = tostring(var.max_retry_attempts)
    RETRY_DELAY_SECONDS = tostring(var.retry_delay_seconds)

    # Build Configuration
    SCM_DO_BUILD_DURING_DEPLOYMENT = "false"
    ENABLE_ORYX_BUILD              = "false"
    WEBSITE_RUN_FROM_PACKAGE       = "1"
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

# Orchestrator - Storage Blob Reader Access (na storage de ingestão onde estão os documentos)
resource "azurerm_role_assignment" "orchestrator_storage" {
  scope                = azurerm_storage_account.ingestion.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

# Orchestrator - Cosmos DB Access
# NOTE: Using connection string from Key Vault instead of RBAC
# Connection string is configured in app_settings: COSMOS_DB_CONNECTION_STRING

# Orchestrator - Key Vault Access
resource "azurerm_key_vault_access_policy" "orchestrator" {
  key_vault_id = azurerm_key_vault.functions.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_function_app.orchestrator.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# Orchestrator - Own Storage Account Access (for AzureWebJobsStorage)
resource "azurerm_role_assignment" "orchestrator_own_storage_blob" {
  scope                = azurerm_storage_account.orchestrator.id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

resource "azurerm_role_assignment" "orchestrator_own_storage_queue" {
  scope                = azurerm_storage_account.orchestrator.id
  role_definition_name = "Storage Queue Data Contributor"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

resource "azurerm_role_assignment" "orchestrator_own_storage_table" {
  scope                = azurerm_storage_account.orchestrator.id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_linux_function_app.orchestrator.identity[0].principal_id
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
resource "azurerm_role_assignment" "ingestion_search_index" {
  scope                = data.azurerm_search_service.main.id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Search Service Contributor Access (para gerenciar índices)
resource "azurerm_role_assignment" "ingestion_search_service" {
  scope                = data.azurerm_search_service.main.id
  role_definition_name = "Search Service Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Storage Blob Contributor Access (na storage de ingestão onde estão os documentos)
resource "azurerm_role_assignment" "ingestion_storage" {
  scope                = azurerm_storage_account.ingestion.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Cosmos DB Access
# NOTE: Using connection string from Key Vault instead of RBAC
# Connection string is configured in app_settings: COSMOS_DB_CONNECTION_STRING

# Ingestion - Document Intelligence Access (AI Services multi-service)
resource "azurerm_role_assignment" "ingestion_document_intelligence" {
  scope                = data.azurerm_cognitive_account.ai_services.id
  role_definition_name = "Cognitive Services User"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# Ingestion - Key Vault Access
resource "azurerm_key_vault_access_policy" "ingestion" {
  key_vault_id = azurerm_key_vault.functions.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_function_app.ingestion.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# Ingestion - Own Storage Account Access (for AzureWebJobsStorage)
resource "azurerm_role_assignment" "ingestion_own_storage_blob" {
  scope                = azurerm_storage_account.ingestion.id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

resource "azurerm_role_assignment" "ingestion_own_storage_queue" {
  scope                = azurerm_storage_account.ingestion.id
  role_definition_name = "Storage Queue Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

resource "azurerm_role_assignment" "ingestion_own_storage_table" {
  scope                = azurerm_storage_account.ingestion.id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

# ========================================
# STORAGE, EVENT GRID & QUEUES
# Resources defined in storage.tf
# ========================================

# ========================================
# MONITORING & ALERTS  
# Resources defined in alerts.tf
# ========================================
