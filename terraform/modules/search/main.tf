data "azurerm_search_service" "existing" {
  count               = var.reuse_search ? 1 : 0
  name                = var.existing_search_name
  resource_group_name = var.existing_search_resource_group
}

resource "azurerm_search_service" "main" {
  count                         = var.reuse_search ? 0 : 1
  name                          = var.search_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku_name
  replica_count                 = 1
  partition_count               = 1
  public_network_access_enabled = !var.network_isolation
  local_authentication_enabled  = false
  authentication_failure_mode   = "http401WithBearerChallenge"
  semantic_search_sku           = var.semantic_search

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# Store Search admin key in Key Vault
resource "azurerm_key_vault_secret" "search_key" {
  count        = var.reuse_search ? 0 : 1
  name         = "azureSearchKey"
  value        = azurerm_search_service.main[0].primary_key
  key_vault_id = var.key_vault_id
  tags         = var.tags
}

locals {
  search_id       = var.reuse_search ? data.azurerm_search_service.existing[0].id : azurerm_search_service.main[0].id
  search_name     = var.reuse_search ? data.azurerm_search_service.existing[0].name : azurerm_search_service.main[0].name
  search_endpoint = var.reuse_search ? "https://${data.azurerm_search_service.existing[0].name}.search.windows.net/" : "https://${azurerm_search_service.main[0].name}.search.windows.net/"
}
