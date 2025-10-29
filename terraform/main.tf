# Data Sources
data "azurerm_client_config" "current" {}

# Generate unique resource token
resource "random_string" "resource_token" {
  length  = 13
  special = false
  upper   = false
}

locals {
  resource_token      = random_string.resource_token.result
  resource_group_name = var.resource_group_name != "" ? var.resource_group_name : "rg-${var.environment_name}"
  vnet_name           = var.vnet_name != "" ? var.vnet_name : "vnet-${var.environment_name}-${local.resource_token}"

  tags = merge(
    {
      "azd-env-name" = var.environment_name
    },
    var.deployment_tags
  )

  # Resource names
  openai_name               = "aoai-${var.environment_name}-${local.resource_token}"
  search_name               = "srch-${var.environment_name}-${local.resource_token}"
  storage_name              = "st${replace(var.environment_name, "-", "")}${local.resource_token}"
  cosmos_name               = "cosmos-${var.environment_name}-${local.resource_token}"
  keyvault_name             = "kv-${substr(local.resource_token, 0, 10)}"
  app_insights_name         = "appi-${var.environment_name}-${local.resource_token}"
  log_analytics_name        = "log-${var.environment_name}-${local.resource_token}"
  app_service_plan_name     = "asp-${var.environment_name}-${local.resource_token}"
  app_service_name          = "app-${var.environment_name}-${local.resource_token}"
  orchestrator_func_name    = var.orchestrator_function_name != "" ? var.orchestrator_function_name : "func-orch-${var.environment_name}-${local.resource_token}"
  data_ingestion_func_name  = var.data_ingestion_function_name != "" ? var.data_ingestion_function_name : "func-ing-${var.environment_name}-${local.resource_token}"
  orchestrator_storage_name = "storch${replace(var.environment_name, "-", "")}${local.resource_token}"
  ingestion_storage_name    = "sting${replace(var.environment_name, "-", "")}${local.resource_token}"
  load_testing_name         = "lt-${var.environment_name}-${local.resource_token}"
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.tags
}

# Network Module
module "network" {
  source = "./modules/network"
  count  = var.network_isolation ? 1 : 0

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  vnet_name           = local.vnet_name
  vnet_address_space  = [var.vnet_address]

  ai_subnet_prefix              = var.ai_subnet_prefix
  app_integration_subnet_prefix = var.app_integration_subnet_prefix
  app_service_subnet_prefix     = var.app_service_subnet_prefix
  database_subnet_prefix        = var.database_subnet_prefix
  bastion_subnet_prefix         = var.bastion_subnet_prefix

  tags = local.tags

  depends_on = [azurerm_resource_group.main]
}

# Private DNS Zones Module (only when network isolation is enabled)
module "dns" {
  source = "./modules/dns"
  count  = var.network_isolation ? 1 : 0

  resource_group_name = azurerm_resource_group.main.name
  vnet_id             = module.network[0].vnet_id
  vnet_name           = local.vnet_name

  create_blob_dns      = true
  create_cosmos_dns    = true
  create_keyvault_dns  = true
  create_websites_dns  = true
  create_cognitive_dns = true
  create_openai_dns    = true
  create_search_dns    = true

  tags = local.tags

  depends_on = [module.network]
}

# Monitoring Module
module "monitoring" {
  source = "./modules/monitoring"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  app_insights_name   = local.app_insights_name
  log_analytics_name  = local.log_analytics_name

  tags = local.tags

  depends_on = [azurerm_resource_group.main]
}

# Security Module (Key Vault)
module "security" {
  source = "./modules/security"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  key_vault_name      = local.keyvault_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  principal_id        = var.principal_id

  network_isolation = var.network_isolation
  subnet_id         = var.network_isolation ? module.network[0].ai_subnet_id : null

  reuse_keyvault                   = var.reuse_keyvault
  existing_keyvault_resource_group = var.existing_keyvault_resource_group
  existing_keyvault_name           = var.existing_keyvault_name

  tags = local.tags

  depends_on = [azurerm_resource_group.main]
}

# Storage Module
module "storage" {
  source = "./modules/storage"

  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  storage_account_name = local.storage_name
  container_name       = var.azure_storage_container

  network_isolation = var.network_isolation
  subnet_ids        = var.network_isolation ? [module.network[0].ai_subnet_id] : []

  reuse_storage                   = var.reuse_storage
  existing_storage_resource_group = var.existing_storage_resource_group
  existing_storage_name           = var.existing_storage_name

  tags = local.tags

  depends_on = [azurerm_resource_group.main]
}

# AI Services Module (Azure OpenAI)
module "ai_services" {
  source = "./modules/ai"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  openai_name         = local.openai_name
  key_vault_id        = module.security.key_vault_id

  chat_gpt_deployment_name = var.chat_gpt_deployment_name
  chat_gpt_model_name      = var.chat_gpt_model_name
  chat_gpt_model_version   = var.chat_gpt_model_version
  chat_gpt_model_capacity  = var.chat_gpt_model_capacity

  embedding_deployment_name = var.embedding_deployment_name
  embedding_model_name      = var.embedding_model_name
  embedding_model_version   = var.embedding_model_version
  embedding_model_capacity  = var.embedding_model_capacity

  network_isolation = var.network_isolation
  subnet_id         = var.network_isolation ? module.network[0].ai_subnet_id : null

  reuse_aoai                   = var.reuse_aoai
  existing_aoai_resource_group = var.existing_aoai_resource_group
  existing_aoai_name           = var.existing_aoai_name

  tags = local.tags

  depends_on = [module.security]
}

# AI Search Module
module "search" {
  source = "./modules/search"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  search_name         = local.search_name
  sku_name            = var.azure_search_sku
  semantic_search     = var.search_semantic_search
  key_vault_id        = module.security.key_vault_id

  network_isolation = var.network_isolation
  subnet_id         = var.network_isolation ? module.network[0].ai_subnet_id : null

  reuse_search                   = var.reuse_search
  existing_search_resource_group = var.existing_search_resource_group
  existing_search_name           = var.existing_search_name

  tags = local.tags

  depends_on = [module.security]
}

# Database Module (Cosmos DB)
module "database" {
  source = "./modules/database"

  resource_group_name     = azurerm_resource_group.main.name
  location                = var.location
  cosmos_account_name     = local.cosmos_name
  cosmos_database_name    = var.azure_cosmos_database_name
  conversations_container = var.azure_cosmos_container_name
  datasources_container   = var.azure_cosmos_datasource_container_name
  key_vault_id            = module.security.key_vault_id

  network_isolation = var.network_isolation
  subnet_id         = var.network_isolation ? module.network[0].database_subnet_id : null

  reuse_cosmos                   = var.reuse_cosmos
  existing_cosmos_resource_group = var.existing_cosmos_resource_group
  existing_cosmos_name           = var.existing_cosmos_name

  tags = local.tags

  depends_on = [module.security]
}

# Compute Module (App Service Plan, Function Apps, Web App)
module "compute" {
  source = "./modules/compute"

  resource_group_name          = azurerm_resource_group.main.name
  location                     = var.location
  app_service_plan_name        = local.app_service_plan_name
  app_service_plan_sku         = var.app_service_sku_name
  app_service_name             = local.app_service_name
  orchestrator_function_name   = local.orchestrator_func_name
  data_ingestion_function_name = local.data_ingestion_func_name
  orchestrator_storage_name    = local.orchestrator_storage_name
  ingestion_storage_name       = local.ingestion_storage_name

  functions_runtime         = var.functions_runtime
  functions_runtime_version = var.functions_runtime_version

  app_insights_connection_string   = module.monitoring.app_insights_connection_string
  app_insights_instrumentation_key = module.monitoring.app_insights_instrumentation_key

  openai_endpoint      = module.ai_services.openai_endpoint
  openai_api_version   = "2024-02-01"
  search_endpoint      = module.search.search_endpoint
  storage_account_name = module.storage.storage_account_name
  cosmos_endpoint      = module.database.cosmos_endpoint
  cosmos_database_name = var.azure_cosmos_database_name
  key_vault_uri        = module.security.key_vault_uri

  chat_gpt_deployment_name  = var.chat_gpt_deployment_name
  embedding_deployment_name = var.embedding_deployment_name
  chunk_num_tokens          = var.chunk_num_tokens
  chunk_min_size            = var.chunk_min_size
  chunk_token_overlap       = var.chunk_token_overlap

  network_isolation         = var.network_isolation
  app_integration_subnet_id = var.network_isolation ? module.network[0].app_integration_subnet_id : null
  app_service_subnet_id     = var.network_isolation ? module.network[0].app_service_subnet_id : null

  tags = local.tags

  depends_on = [
    module.monitoring,
    module.ai_services,
    module.search,
    module.storage,
    module.database
  ]
}

# Load Testing Module (Optional)
module "load_testing" {
  source = "./modules/loadtesting"
  count  = var.provision_load_testing ? 1 : 0

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  load_testing_name   = local.load_testing_name

  tags = local.tags

  depends_on = [azurerm_resource_group.main]
}

# VM Module (Optional)
module "vm" {
  source = "./modules/vm"
  count  = var.deploy_vm ? 1 : 0

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  vm_name             = "vm-dsvm-${var.environment_name}"
  vm_size             = var.vm_size
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password

  subnet_id    = var.network_isolation ? module.network[0].bastion_subnet_id : null
  key_vault_id = module.security.key_vault_id

  tags = local.tags

  depends_on = [module.network, module.security]
}

# RBAC Assignments
module "rbac" {
  source = "./modules/security/rbac"

  principal_id = var.principal_id

  openai_id    = module.ai_services.openai_id
  search_id    = module.search.search_id
  storage_id   = module.storage.storage_account_id
  cosmos_id    = module.database.cosmos_account_id
  key_vault_id = module.security.key_vault_id

  orchestrator_principal_id   = module.compute.orchestrator_function_principal_id
  data_ingestion_principal_id = module.compute.data_ingestion_function_principal_id
  app_service_principal_id    = module.compute.app_service_principal_id

  depends_on = [
    module.ai_services,
    module.search,
    module.storage,
    module.database,
    module.security,
    module.compute
  ]
}
