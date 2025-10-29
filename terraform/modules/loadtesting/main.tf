resource "azurerm_load_test" "main" {
  name                = var.load_testing_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
