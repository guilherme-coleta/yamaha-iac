output "app_service_plan_id" {
  value = azurerm_service_plan.main.id
}

output "app_service_plan_name" {
  value = azurerm_service_plan.main.name
}

output "app_service_id" {
  value = azurerm_linux_web_app.main.id
}

output "app_service_name" {
  value = azurerm_linux_web_app.main.name
}

output "app_service_default_hostname" {
  value = azurerm_linux_web_app.main.default_hostname
}

output "app_service_principal_id" {
  value = azurerm_linux_web_app.main.identity[0].principal_id
}

output "orchestrator_function_id" {
  value = azurerm_linux_function_app.orchestrator.id
}

output "orchestrator_function_name" {
  value = azurerm_linux_function_app.orchestrator.name
}

output "orchestrator_function_default_hostname" {
  value = azurerm_linux_function_app.orchestrator.default_hostname
}

output "orchestrator_function_principal_id" {
  value = azurerm_linux_function_app.orchestrator.identity[0].principal_id
}

output "data_ingestion_function_id" {
  value = azurerm_linux_function_app.data_ingestion.id
}

output "data_ingestion_function_name" {
  value = azurerm_linux_function_app.data_ingestion.name
}

output "data_ingestion_function_default_hostname" {
  value = azurerm_linux_function_app.data_ingestion.default_hostname
}

output "data_ingestion_function_principal_id" {
  value = azurerm_linux_function_app.data_ingestion.identity[0].principal_id
}
