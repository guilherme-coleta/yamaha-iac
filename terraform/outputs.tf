# ========================================
# ORCHESTRATOR FUNCTION OUTPUTS
# ========================================

output "orchestrator_function_id" {
  description = "ID of the orchestrator function app"
  value       = azurerm_linux_function_app.orchestrator.id
}

output "orchestrator_function_name" {
  description = "Name of the orchestrator function app"
  value       = azurerm_linux_function_app.orchestrator.name
}

output "orchestrator_function_hostname" {
  description = "Default hostname of the orchestrator function app"
  value       = azurerm_linux_function_app.orchestrator.default_hostname
}

output "orchestrator_function_url" {
  description = "URL of the orchestrator function app"
  value       = "https://${azurerm_linux_function_app.orchestrator.default_hostname}"
}

output "orchestrator_function_principal_id" {
  description = "Principal ID of the orchestrator function managed identity"
  value       = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

output "orchestrator_storage_name" {
  description = "Name of the orchestrator storage account"
  value       = azurerm_storage_account.orchestrator.name
}

# ========================================
# DATA INGESTION FUNCTION OUTPUTS
# ========================================

output "ingestion_function_id" {
  description = "ID of the data ingestion function app"
  value       = azurerm_linux_function_app.ingestion.id
}

output "ingestion_function_name" {
  description = "Name of the data ingestion function app"
  value       = azurerm_linux_function_app.ingestion.name
}

output "ingestion_function_hostname" {
  description = "Default hostname of the data ingestion function app"
  value       = azurerm_linux_function_app.ingestion.default_hostname
}

output "ingestion_function_url" {
  description = "URL of the data ingestion function app"
  value       = "https://${azurerm_linux_function_app.ingestion.default_hostname}"
}

output "ingestion_function_principal_id" {
  description = "Principal ID of the data ingestion function managed identity"
  value       = azurerm_linux_function_app.ingestion.identity[0].principal_id
}

output "ingestion_storage_name" {
  description = "Name of the ingestion storage account"
  value       = azurerm_storage_account.ingestion.name
}

# ========================================
# KEY VAULT OUTPUTS
# ========================================

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.functions.id
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.functions.name
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.functions.vault_uri
}

# ========================================
# APPLICATION INSIGHTS OUTPUTS
# ========================================

output "app_insights_id" {
  description = "ID of the Application Insights"
  value       = azurerm_application_insights.functions.id
}

output "app_insights_name" {
  description = "Name of the Application Insights"
  value       = azurerm_application_insights.functions.name
}

output "app_insights_instrumentation_key" {
  description = "Instrumentation key of the Application Insights"
  value       = azurerm_application_insights.functions.instrumentation_key
  sensitive   = true
}

output "app_insights_connection_string" {
  description = "Connection string of the Application Insights"
  value       = azurerm_application_insights.functions.connection_string
  sensitive   = true
}

# ========================================
# STORAGE OUTPUTS
# ========================================

output "event_grid_topic_id" {
  description = "ID of the Event Grid system topic"
  value       = azurerm_eventgrid_system_topic.storage_events.id
}

output "storage_containers" {
  description = "List of created storage containers"
  value       = [for c in azurerm_storage_container.processing_containers : c.name]
}

output "processing_queue_name" {
  description = "Name of the processing queue"
  value       = azurerm_storage_queue.processing_queue.name
}

output "poison_queue_name" {
  description = "Name of the poison queue"
  value       = azurerm_storage_queue.poison_queue.name
}

output "eventgrid_blob_created_subscriptions" {
  description = "Event Grid subscriptions for BlobCreated"
  value = {
    for k, v in azurerm_eventgrid_system_topic_event_subscription.blob_created : k => {
      name = v.name
      id   = v.id
    }
  }
}

output "eventgrid_blob_deleted_subscriptions" {
  description = "Event Grid subscriptions for BlobDeleted"
  value = {
    for k, v in azurerm_eventgrid_system_topic_event_subscription.blob_deleted : k => {
      name = v.name
      id   = v.id
    }
  }
}

# ========================================
# SUMMARY OUTPUTS
# ========================================

output "resource_group_name" {
  description = "Name of the resource group"
  value       = var.resource_group_name
}

output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    key_vault = {
      name = azurerm_key_vault.functions.name
      uri  = azurerm_key_vault.functions.vault_uri
    }
    orchestrator = {
      name         = azurerm_linux_function_app.orchestrator.name
      url          = "https://${azurerm_linux_function_app.orchestrator.default_hostname}"
      principal_id = azurerm_linux_function_app.orchestrator.identity[0].principal_id
    }
    ingestion = {
      name         = azurerm_linux_function_app.ingestion.name
      url          = "https://${azurerm_linux_function_app.ingestion.default_hostname}"
      principal_id = azurerm_linux_function_app.ingestion.identity[0].principal_id
    }
  }
}
