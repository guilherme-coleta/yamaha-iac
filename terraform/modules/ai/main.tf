data "azurerm_cognitive_account" "existing" {
  count               = var.reuse_aoai ? 1 : 0
  name                = var.existing_aoai_name
  resource_group_name = var.existing_aoai_resource_group
}

resource "azurerm_cognitive_account" "openai" {
  count               = var.reuse_aoai ? 0 : 1
  name                = var.openai_name
  location            = var.location
  resource_group_name = var.resource_group_name
  kind                = "OpenAI"
  sku_name            = "S0"

  custom_subdomain_name         = var.openai_name
  public_network_access_enabled = !var.network_isolation

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

resource "azurerm_cognitive_deployment" "chat_gpt" {
  count                = var.reuse_aoai ? 0 : 1
  name                 = var.chat_gpt_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai[0].id

  model {
    format  = "OpenAI"
    name    = var.chat_gpt_model_name
    version = var.chat_gpt_model_version
  }

  scale {
    type     = "Standard"
    capacity = var.chat_gpt_model_capacity
  }
}

resource "azurerm_cognitive_deployment" "embedding" {
  count                = var.reuse_aoai ? 0 : 1
  name                 = var.embedding_deployment_name
  cognitive_account_id = azurerm_cognitive_account.openai[0].id

  model {
    format  = "OpenAI"
    name    = var.embedding_model_name
    version = var.embedding_model_version
  }

  scale {
    type     = "Standard"
    capacity = var.embedding_model_capacity
  }

  depends_on = [azurerm_cognitive_deployment.chat_gpt]
}

# Store OpenAI key in Key Vault
resource "azurerm_key_vault_secret" "openai_key" {
  count        = var.reuse_aoai ? 0 : 1
  name         = "azureOpenAIKey"
  value        = azurerm_cognitive_account.openai[0].primary_access_key
  key_vault_id = var.key_vault_id
  tags         = var.tags
}

locals {
  openai_id       = var.reuse_aoai ? data.azurerm_cognitive_account.existing[0].id : azurerm_cognitive_account.openai[0].id
  openai_name     = var.reuse_aoai ? data.azurerm_cognitive_account.existing[0].name : azurerm_cognitive_account.openai[0].name
  openai_endpoint = var.reuse_aoai ? data.azurerm_cognitive_account.existing[0].endpoint : azurerm_cognitive_account.openai[0].endpoint
}
