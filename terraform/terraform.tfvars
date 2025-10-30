# ========================================
# BASIC CONFIGURATION
# ========================================

resource_group_name = "rg-gptragztachat"
location            = "westus3"

# Principal ID for Key Vault access (get with: az ad signed-in-user show --query id -o tsv)
principal_id = "b99e1475-3769-42d2-aa8b-4855b40d4c8d"

# ========================================
# LOG ANALYTICS WORKSPACE (REUSE EXISTING)
# ========================================

# Reuse existing Log Analytics Workspace instead of creating a new one
log_analytics_workspace_id = "/subscriptions/e822a44e-1b4b-4e02-b27b-b8f58ffadd7b/resourceGroups/rg-gptragztachat/providers/Microsoft.OperationalInsights/workspaces/appins0-pttroylcn4av2-law"

# ========================================
# EXISTING RESOURCES (from main infrastructure)
# ========================================

app_service_plan_name = "appplan0-pttroylcn4av2"
storage_account_name  = "strag0pttroylcn4av2" # Main storage for documents
cosmos_account_name   = "dbgpt0-pttroylcn4av2"
search_service_name   = "search0-pttroylcn4av2"
openai_service_name   = "oai0-pttroylcn4av2"
ai_services_name      = "ai0-pttroylcn4av2"

# ========================================
# NEW RESOURCES (will be created)
# ========================================

# New Key Vault for the functions
key_vault_name = "kv-aicoe-001"

# Orchestrator Function
orchestrator_function_name = "func-orch-aicoe-001"
orchestrator_storage_name  = "storchaicoe001"

# Data Ingestion Function
ingestion_function_name = "func-ingest-aicoe-001"
ingestion_storage_name  = "stingestaicoe001"

# ========================================
# RUNTIME CONFIGURATION
# ========================================

python_version = "3.12"

# ========================================
# ORCHESTRATOR CONFIGURATION
# ========================================

orchestrator_api_prefix                  = "/api"
orchestrator_api_title                   = "Orchestrator API"
orchestrator_api_version                 = "1.0.0"
orchestrator_cors_origins                = "*"
orchestrator_enable_cors                 = "true"
orchestrator_enable_history              = "true"
orchestrator_cosmos_history_collection   = "conversations"
orchestrator_cosmos_history_database     = "aicoeconversations"
orchestrator_default_top_k               = "5"
orchestrator_max_top_k                   = "20"
orchestrator_search_score_threshold      = "0.7"
orchestrator_temperature                 = "0.7"
orchestrator_max_tokens_response         = "1000"
orchestrator_max_history_messages        = "10"
orchestrator_log_level                   = "INFO"
orchestrator_websites_port               = "8000"
orchestrator_http_logging_retention_days = "3"
orchestrator_container_start_time_limit  = "600"
orchestrator_use_keyvault                = "true"
orchestrator_use_managed_identity        = "true"
orchestrator_environment                 = "azure"
orchestrator_enable_app_service_storage  = "false"
orchestrator_xdg_cache_home              = "/tmp/.cache"

# ========================================
# AZURE OPENAI CONFIGURATION
# ========================================

openai_api_version        = "2024-08-01-preview"
chat_deployment_name      = "chat"
embedding_deployment_name = "text-embedding"

# ========================================
# COSMOS DB CONFIGURATION
# ========================================

# Cosmos DB for Ingestion
cosmos_ingestion_database_name   = "aicoeingestor"
cosmos_ingestion_collection_name = "ProcessingJobs"

# ========================================
# AZURE AI SEARCH CONFIGURATION
# ========================================

search_index_name   = "yamaha-manuals-index"
search_index_suffix = ""

# ========================================
# MONITORING CONFIGURATION
# ========================================

enable_monitoring = true
alert_email       = "your-email@example.com"
alert_webhook_url = "" # Optional: Teams/Slack webhook
project_name      = "aicoe-rag"

# ========================================
# STORAGE CONTAINERS
# Format: <business_unit>-<category>
# ========================================

storage_containers = [
  "motorcycles-accessory-installation-guide",
  "motorcycles-owner-manuals",
  "motorcycles-service-manuals",
  "motorcycles-technical-bulletins"
]

# ========================================
# IMAGE PROCESSING CONFIGURATION
# ========================================

image_container_name        = "aicoe-images"
image_processing_queue_name = "image-processing-aicoe"
image_storage_format        = "JPEG"
image_jpeg_quality          = 60
image_max_dimension         = 800

# ========================================
# TEXT PROCESSING CONFIGURATION
# ========================================

text_processing_queue_name = "text-processing-aicoe"

# ========================================
# APPLICATION CONFIGURATION
# ========================================

ingestion_app_version = "1.0.0"
environment           = "production"

# ========================================
# FEATURE FLAGS
# ========================================

enable_auto_indexing     = true
enable_image_extraction  = true
enable_vector_search     = true
enable_telemetry         = true
warn_on_missing_metadata = true

# ========================================
# RETRY CONFIGURATION
# ========================================

max_retry_attempts  = 3
retry_delay_seconds = 5

# ========================================
# CHUNKING CONFIGURATION
# ========================================

chunk_num_tokens    = 512
chunk_min_size      = 256
chunk_token_overlap = 128

# ========================================
# NETWORK CONFIGURATION (optional)
# ========================================

enable_vnet_integration = true
vnet_subnet_id          = "/subscriptions/e822a44e-1b4b-4e02-b27b-b8f58ffadd7b/resourceGroups/rg-gptragztachat/providers/Microsoft.Network/virtualNetworks/aivnet0-pttroylcn4av2/subnets/app-int-subnet"

# ========================================
# TAGS
# ========================================

tags = {
  environment = "production"
  project     = "rag-application-aicoe"
  managed_by  = "terraform"
  purpose     = "orchestrator-ingestion-functions"
}
