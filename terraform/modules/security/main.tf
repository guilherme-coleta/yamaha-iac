data "azurerm_key_vault" "existing" {
  count               = var.reuse_keyvault ? 1 : 0
  name                = var.existing_keyvault_name
  resource_group_name = var.existing_keyvault_resource_group
}

resource "azurerm_key_vault" "main" {
  count                      = var.reuse_keyvault ? 0 : 1
  name                       = var.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  public_network_access_enabled = !var.network_isolation

  network_acls {
    bypass         = "AzureServices"
    default_action = var.network_isolation ? "Deny" : "Allow"
  }

  tags = var.tags
}

resource "azurerm_key_vault_access_policy" "user" {
  count        = var.reuse_keyvault ? 0 : 1
  key_vault_id = azurerm_key_vault.main[0].id
  tenant_id    = var.tenant_id
  object_id    = var.principal_id

  key_permissions = [
    "Get", "List", "Create", "Delete", "Update", "Purge"
  ]

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Purge"
  ]

  certificate_permissions = [
    "Get", "List", "Create", "Delete", "Update", "Purge"
  ]
}

locals {
  key_vault_id   = var.reuse_keyvault ? data.azurerm_key_vault.existing[0].id : azurerm_key_vault.main[0].id
  key_vault_name = var.reuse_keyvault ? data.azurerm_key_vault.existing[0].name : azurerm_key_vault.main[0].name
  key_vault_uri  = var.reuse_keyvault ? data.azurerm_key_vault.existing[0].vault_uri : azurerm_key_vault.main[0].vault_uri
}
