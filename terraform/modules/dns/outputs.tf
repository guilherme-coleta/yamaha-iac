output "blob_dns_zone_id" {
  description = "ID of the Blob Storage Private DNS Zone"
  value       = var.create_blob_dns ? azurerm_private_dns_zone.blob[0].id : null
}

output "documents_dns_zone_id" {
  description = "ID of the Cosmos DB Private DNS Zone"
  value       = var.create_cosmos_dns ? azurerm_private_dns_zone.documents[0].id : null
}

output "vault_dns_zone_id" {
  description = "ID of the Key Vault Private DNS Zone"
  value       = var.create_keyvault_dns ? azurerm_private_dns_zone.vault[0].id : null
}

output "websites_dns_zone_id" {
  description = "ID of the Websites Private DNS Zone"
  value       = var.create_websites_dns ? azurerm_private_dns_zone.websites[0].id : null
}

output "cognitive_services_dns_zone_id" {
  description = "ID of the Cognitive Services Private DNS Zone"
  value       = var.create_cognitive_dns ? azurerm_private_dns_zone.cognitive_services[0].id : null
}

output "openai_dns_zone_id" {
  description = "ID of the OpenAI Private DNS Zone"
  value       = var.create_openai_dns ? azurerm_private_dns_zone.openai[0].id : null
}

output "search_dns_zone_id" {
  description = "ID of the Search Private DNS Zone"
  value       = var.create_search_dns ? azurerm_private_dns_zone.search[0].id : null
}
