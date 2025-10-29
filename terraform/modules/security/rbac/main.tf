# Cognitive Services OpenAI User role
data "azurerm_role_definition" "cognitive_services_openai_user" {
  name = "Cognitive Services OpenAI User"
}

# Storage Blob Data Contributor role
data "azurerm_role_definition" "storage_blob_data_contributor" {
  name = "Storage Blob Data Contributor"
}

# Storage Blob Data Reader role
data "azurerm_role_definition" "storage_blob_data_reader" {
  name = "Storage Blob Data Reader"
}

# Search Index Data Contributor role
data "azurerm_role_definition" "search_index_data_contributor" {
  name = "Search Index Data Contributor"
}

# Search Index Data Reader role
data "azurerm_role_definition" "search_index_data_reader" {
  name = "Search Index Data Reader"
}

# Search Service Contributor role
data "azurerm_role_definition" "search_service_contributor" {
  name = "Search Service Contributor"
}

# Cosmos DB Built-in Data Contributor role
data "azurerm_role_definition" "cosmos_db_data_contributor" {
  name = "Cosmos DB Built-in Data Contributor"
}

# ========================================
# USER ROLE ASSIGNMENTS
# ========================================

# User - OpenAI Access
resource "azurerm_role_assignment" "user_openai" {
  scope                = var.openai_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = var.principal_id
}

# User - Search Access
resource "azurerm_role_assignment" "user_search_contributor" {
  scope                = var.search_id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = var.principal_id
}

resource "azurerm_role_assignment" "user_search_service" {
  scope                = var.search_id
  role_definition_name = "Search Service Contributor"
  principal_id         = var.principal_id
}

# User - Storage Access
resource "azurerm_role_assignment" "user_storage" {
  scope                = var.storage_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.principal_id
}

# User - Cosmos DB Access
resource "azurerm_role_assignment" "user_cosmos" {
  scope                = var.cosmos_id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = var.principal_id
}

# ========================================
# ORCHESTRATOR FUNCTION ROLE ASSIGNMENTS
# ========================================

# Orchestrator - OpenAI Access
resource "azurerm_role_assignment" "orchestrator_openai" {
  scope                = var.openai_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = var.orchestrator_principal_id
}

# Orchestrator - Search Access
resource "azurerm_role_assignment" "orchestrator_search_reader" {
  scope                = var.search_id
  role_definition_name = "Search Index Data Reader"
  principal_id         = var.orchestrator_principal_id
}

# Orchestrator - Storage Access
resource "azurerm_role_assignment" "orchestrator_storage" {
  scope                = var.storage_id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = var.orchestrator_principal_id
}

# Orchestrator - Cosmos DB Access
resource "azurerm_role_assignment" "orchestrator_cosmos" {
  scope                = var.cosmos_id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = var.orchestrator_principal_id
}

# Orchestrator - Key Vault Access
resource "azurerm_key_vault_access_policy" "orchestrator" {
  key_vault_id = var.key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = var.orchestrator_principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# ========================================
# DATA INGESTION FUNCTION ROLE ASSIGNMENTS
# ========================================

# Data Ingestion - OpenAI Access (for embeddings)
resource "azurerm_role_assignment" "ingestion_openai" {
  scope                = var.openai_id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = var.data_ingestion_principal_id
}

# Data Ingestion - Search Access
resource "azurerm_role_assignment" "ingestion_search_contributor" {
  scope                = var.search_id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = var.data_ingestion_principal_id
}

# Data Ingestion - Storage Access
resource "azurerm_role_assignment" "ingestion_storage" {
  scope                = var.storage_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.data_ingestion_principal_id
}

# Data Ingestion - Cosmos DB Access
resource "azurerm_role_assignment" "ingestion_cosmos" {
  scope                = var.cosmos_id
  role_definition_name = "Cosmos DB Built-in Data Contributor"
  principal_id         = var.data_ingestion_principal_id
}

# Data Ingestion - Key Vault Access
resource "azurerm_key_vault_access_policy" "ingestion" {
  key_vault_id = var.key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = var.data_ingestion_principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# ========================================
# APP SERVICE ROLE ASSIGNMENTS
# ========================================

# App Service - Key Vault Access
resource "azurerm_key_vault_access_policy" "app_service" {
  key_vault_id = var.key_vault_id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = var.app_service_principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# Get current client config
data "azurerm_client_config" "current" {}
