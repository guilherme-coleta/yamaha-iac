variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "search_name" {
  type = string
}

variable "sku_name" {
  type = string
}

variable "semantic_search" {
  type = string
}

variable "key_vault_id" {
  type = string
}

variable "network_isolation" {
  type    = bool
  default = false
}

variable "subnet_id" {
  type    = string
  default = null
}

variable "reuse_search" {
  type    = bool
  default = false
}

variable "existing_search_resource_group" {
  type    = string
  default = ""
}

variable "existing_search_name" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
