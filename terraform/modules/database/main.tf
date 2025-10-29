data "azurerm_cosmosdb_account" "existing" {
  count               = var.reuse_cosmos ? 1 : 0
  name                = var.existing_cosmos_name
  resource_group_name = var.existing_cosmos_resource_group
}

resource "azurerm_cosmosdb_account" "main" {
  count               = var.reuse_cosmos ? 0 : 1
  name                = var.cosmos_account_name
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"

  public_network_access_enabled = !var.network_isolation

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  capabilities {
    name = "EnableServerless"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

resource "azurerm_cosmosdb_sql_database" "main" {
  count               = var.reuse_cosmos ? 0 : 1
  name                = var.cosmos_database_name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.main[0].name
}

resource "azurerm_cosmosdb_sql_container" "conversations" {
  count                 = var.reuse_cosmos ? 0 : 1
  name                  = var.conversations_container
  resource_group_name   = var.resource_group_name
  account_name          = azurerm_cosmosdb_account.main[0].name
  database_name         = azurerm_cosmosdb_sql_database.main[0].name
  partition_key_paths   = ["/userId"]
  partition_key_version = 2

  indexing_policy {
    indexing_mode = "consistent"

    included_path {
      path = "/*"
    }
  }
}

resource "azurerm_cosmosdb_sql_container" "datasources" {
  count                 = var.reuse_cosmos ? 0 : 1
  name                  = var.datasources_container
  resource_group_name   = var.resource_group_name
  account_name          = azurerm_cosmosdb_account.main[0].name
  database_name         = azurerm_cosmosdb_sql_database.main[0].name
  partition_key_paths   = ["/userId"]
  partition_key_version = 2

  indexing_policy {
    indexing_mode = "consistent"

    included_path {
      path = "/*"
    }
  }
}

# Store Cosmos DB key in Key Vault
resource "azurerm_key_vault_secret" "cosmos_key" {
  count        = var.reuse_cosmos ? 0 : 1
  name         = "azureDBkey"
  value        = azurerm_cosmosdb_account.main[0].primary_key
  key_vault_id = var.key_vault_id
  tags         = var.tags
}

locals {
  cosmos_account_id   = var.reuse_cosmos ? data.azurerm_cosmosdb_account.existing[0].id : azurerm_cosmosdb_account.main[0].id
  cosmos_account_name = var.reuse_cosmos ? data.azurerm_cosmosdb_account.existing[0].name : azurerm_cosmosdb_account.main[0].name
  cosmos_endpoint     = var.reuse_cosmos ? data.azurerm_cosmosdb_account.existing[0].endpoint : azurerm_cosmosdb_account.main[0].endpoint
}
