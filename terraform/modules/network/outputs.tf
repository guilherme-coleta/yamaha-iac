output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "ai_subnet_id" {
  description = "ID of the AI subnet"
  value       = azurerm_subnet.ai.id
}

output "app_integration_subnet_id" {
  description = "ID of the app integration subnet"
  value       = azurerm_subnet.app_integration.id
}

output "app_service_subnet_id" {
  description = "ID of the app service subnet"
  value       = azurerm_subnet.app_service.id
}

output "database_subnet_id" {
  description = "ID of the database subnet"
  value       = azurerm_subnet.database.id
}

output "bastion_subnet_id" {
  description = "ID of the bastion subnet"
  value       = azurerm_subnet.bastion.id
}
