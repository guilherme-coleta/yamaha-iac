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
# SUMMARY OUTPUTS
# ========================================

output "resource_group_name" {
  description = "Name of the resource group"
  value       = var.resource_group_name
}

output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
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
