data "azurerm_storage_account" "existing" {
  count               = var.reuse_storage ? 1 : 0
  name                = var.existing_storage_name
  resource_group_name = var.existing_storage_resource_group
}

resource "azurerm_storage_account" "main" {
  count                    = var.reuse_storage ? 0 : 1
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  public_network_access_enabled = !var.network_isolation

  blob_properties {
    cors_rule {
      allowed_origins    = ["*"]
      allowed_methods    = ["GET", "POST", "PUT", "DELETE", "HEAD", "OPTIONS"]
      allowed_headers    = ["*"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  }

  tags = var.tags
}

resource "azurerm_storage_container" "main" {
  count                 = var.reuse_storage ? 0 : 1
  name                  = var.container_name
  storage_account_name  = azurerm_storage_account.main[0].name
  container_access_type = "private"
}

locals {
  storage_account_id   = var.reuse_storage ? data.azurerm_storage_account.existing[0].id : azurerm_storage_account.main[0].id
  storage_account_name = var.reuse_storage ? data.azurerm_storage_account.existing[0].name : azurerm_storage_account.main[0].name
}
