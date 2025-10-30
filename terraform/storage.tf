# Storage Containers, Queues, and Event Grid Configuration
# Handles automatic blob processing triggers

# ========================================
# STORAGE CONTAINERS
# ========================================

resource "azurerm_storage_container" "processing_containers" {
  for_each = toset(var.storage_containers)

  name                  = each.value
  storage_account_name  = azurerm_storage_account.ingestion.name # Use Ingestion Function's Storage Account
  container_access_type = "private"

  # Containers must be created after Functions because Event Grid subscriptions need function_id
  depends_on = [
    azurerm_linux_function_app.ingestion,
    azurerm_linux_function_app.orchestrator,
    azurerm_storage_account.ingestion
  ]
}

# ========================================
# IMAGE CONTAINER (for extracted images from documents)
# ========================================

resource "azurerm_storage_container" "images" {
  name                  = var.image_container_name
  storage_account_name  = azurerm_storage_account.ingestion.name
  container_access_type = "private"

  depends_on = [
    azurerm_storage_account.ingestion
  ]
}

# ========================================
# PROCESSING QUEUE
# ========================================

resource "azurerm_storage_queue" "processing_queue" {
  name                 = var.processing_queue_name
  storage_account_name = azurerm_storage_account.ingestion.name

  depends_on = [
    azurerm_storage_account.ingestion
  ]
}

# ========================================
# POISON QUEUE
# ========================================

resource "azurerm_storage_queue" "poison_queue" {
  name                 = "${var.processing_queue_name}-poison"
  storage_account_name = azurerm_storage_account.ingestion.name

  depends_on = [
    azurerm_storage_account.ingestion
  ]
}

# ========================================
# EVENT GRID SYSTEM TOPIC
# ========================================

resource "azurerm_eventgrid_system_topic" "storage_events" {
  name                   = "${azurerm_storage_account.ingestion.name}-events"
  resource_group_name    = var.resource_group_name
  location               = var.location
  source_arm_resource_id = azurerm_storage_account.ingestion.id # Use Ingestion Function's Storage Account
  topic_type             = "Microsoft.Storage.StorageAccounts"

  tags = var.tags

  depends_on = [
    azurerm_storage_account.ingestion
  ]
}

# ========================================
# EVENT GRID SUBSCRIPTION - BLOB CREATED
# ========================================

resource "azurerm_eventgrid_system_topic_event_subscription" "blob_created" {
  for_each = toset(var.storage_containers)

  name                = "blob-created-${each.value}"
  system_topic        = azurerm_eventgrid_system_topic.storage_events.name
  resource_group_name = var.resource_group_name

  azure_function_endpoint {
    function_id = "${azurerm_linux_function_app.ingestion.id}/functions/BlobCreated"
  }

  included_event_types = ["Microsoft.Storage.BlobCreated"]

  subject_filter {
    subject_begins_with = "/blobServices/default/containers/${each.value}/"
    subject_ends_with   = ".pdf"
  }

  advanced_filter {
    string_in {
      key    = "data.api"
      values = ["PutBlob", "PutBlockList", "CopyBlob"]
    }
  }

  retry_policy {
    max_delivery_attempts = 30
    event_time_to_live    = 1440
  }

  depends_on = [
    azurerm_storage_container.processing_containers
  ]
}

# ========================================
# EVENT GRID SUBSCRIPTION - BLOB DELETED
# ========================================

resource "azurerm_eventgrid_system_topic_event_subscription" "blob_deleted" {
  for_each = toset(var.storage_containers)

  name                = "blob-deleted-${each.value}"
  system_topic        = azurerm_eventgrid_system_topic.storage_events.name
  resource_group_name = var.resource_group_name

  azure_function_endpoint {
    function_id = "${azurerm_linux_function_app.ingestion.id}/functions/BlobDeleted"
  }

  included_event_types = ["Microsoft.Storage.BlobDeleted"]

  subject_filter {
    subject_begins_with = "/blobServices/default/containers/${each.value}/"
    subject_ends_with   = ".pdf"
  }

  retry_policy {
    max_delivery_attempts = 30
    event_time_to_live    = 1440
  }

  depends_on = [
    azurerm_storage_container.processing_containers
  ]
}
