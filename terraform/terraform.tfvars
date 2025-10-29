# ============================================
# TERRAFORM PARA INFRAESTRUTURA EXISTENTE
# Resource Group: rg-gptragztachat
# Token: pttroylcn4av2
# ============================================

environment_name = "gptragztachat"
location         = "eastus"
principal_id     = "b99e1475-3769-42d2-aa8b-4855b40d4c8d"

network_isolation             = true
vnet_address                  = "10.0.0.0/23"
ai_subnet_prefix              = "10.0.0.0/26"
app_integration_subnet_prefix = "10.0.0.128/26"
app_service_subnet_prefix     = "10.0.0.192/26"
database_subnet_prefix        = "10.0.1.0/26"
bastion_subnet_prefix         = "10.0.0.64/26"

reuse_aoai                   = true
existing_aoai_resource_group = "rg-gptragztachat"
existing_aoai_name           = "oai0-pttroylcn4av2"

chat_gpt_deployment_name       = "chat"
chat_gpt_model_name            = "gpt-4"
chat_gpt_model_version         = "turbo-2024-04-09"
chat_gpt_model_capacity        = 40
chat_gpt_model_deployment_type = "GlobalStandard"

embedding_deployment_name = "embedding"
embedding_model_name      = "text-embedding-ada-002"
embedding_model_version   = "2"
embedding_model_capacity  = 40
embedding_deployment_type = "Standard"
embedding_vector_size     = 3072

openai_api_version           = "2024-10-21"
chat_gpt_llm_monitoring      = true
doc_intelligence_api_version = "2024-11-30"

reuse_search                   = true
existing_search_resource_group = "rg-gptragztachat"
existing_search_name           = "search0-pttroylcn4av2"

azure_search_sku            = "standard"
search_semantic_search      = "free"
search_analyzer_name        = "standard"
use_semantic_reranking      = false
search_index_name           = "ragindex"
search_api_version          = "2024-07-01"
search_index_interval       = "PT1H"
search_use_managed_identity = false
retrieval_approach          = "hybrid"

reuse_storage                   = true
existing_storage_resource_group = "rg-gptragztachat"
existing_storage_name           = "strag0pttroylcn4av2"

azure_storage_container  = "documents"
storage_images_container = "documents-images"
storage_nl2sql_container = "nl2sql"

reuse_cosmos                   = true
existing_cosmos_resource_group = "rg-gptragztachat"
existing_cosmos_name           = "dbgpt0-pttroylcn4av2"

azure_cosmos_database_name             = "conversations"
azure_cosmos_container_name            = "conversations"
azure_cosmos_datasource_container_name = "datasources"

reuse_keyvault                   = true
existing_keyvault_resource_group = "rg-gptragztachat"
existing_keyvault_name           = "kv-pttroylcn4av2"

reuse_vnet                   = true
existing_vnet_resource_group = "rg-gptragztachat"
existing_vnet_name           = "aivnet0-pttroylcn4av2"

reuse_app_service_plan                   = true
existing_app_service_plan_resource_group = "rg-gptragztachat"
existing_app_service_plan_name           = "appplan0-pttroylcn4av2"

app_service_sku_name = "P1v3"

reuse_app_service                   = true
existing_app_service_resource_group = "rg-gptragztachat"
existing_app_service_name           = "webgpt0-pttroylcn4av2"

app_service_runtime_version = "3.12"

reuse_orchestrator_function                   = true
existing_orchestrator_function_resource_group = "rg-gptragztachat"
existing_orchestrator_function_name           = "fnorch0-pttroylcn4av2"

reuse_data_ingestion_function                   = true
existing_data_ingestion_function_resource_group = "rg-gptragztachat"
existing_data_ingestion_function_name           = "fninges0-pttroylcn4av2"

functions_runtime         = "python"
functions_runtime_version = "3.11"

reuse_orchestrator_storage                   = true
existing_orchestrator_storage_resource_group = "rg-gptragztachat"
existing_orchestrator_storage_name           = "strag0pttroylcn4av2orc"

reuse_data_ingestion_storage                   = true
existing_data_ingestion_storage_resource_group = "rg-gptragztachat"
existing_data_ingestion_storage_name           = "strag0pttroylcn4av2ing"

reuse_app_insights                   = true
existing_app_insights_resource_group = "rg-gptragztachat"
existing_app_insights_name           = "appins0-pttroylcn4av2"

reuse_log_analytics                = true
existing_log_analytics_resource_id = "/subscriptions/e822a44e-1b4b-4e02-b27b-b8f58ffadd7b/resourceGroups/rg-gptragztachat/providers/Microsoft.OperationalInsights/workspaces/appins0-pttroylcn4av2-law"

reuse_ai_services                   = true
existing_ai_services_resource_group = "rg-gptragztachat"
existing_ai_services_name           = "ai0-pttroylcn4av2"

orchestrator_messages_language = "en"
speech_recognition_language    = "en-US"
speech_synthesis_language      = "en-US"
speech_synthesis_voice_name    = "en-US-RyanMultilingualNeural"

chunk_num_tokens    = 512
chunk_min_size      = 256
chunk_token_overlap = 128

provision_load_testing = false
deploy_vm              = false
vm_size                = "Standard_D4s_v3"
vm_admin_username      = "azureuser"

deployment_tags = {
  environment = "production"
  project     = "rag-application"
  managed_by  = "terraform"
  imported    = "true"
}
