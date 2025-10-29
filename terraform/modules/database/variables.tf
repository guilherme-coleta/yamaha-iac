variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "cosmos_account_name" {
  type = string
}

variable "cosmos_database_name" {
  type = string
}

variable "conversations_container" {
  type = string
}

variable "datasources_container" {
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

variable "reuse_cosmos" {
  type    = bool
  default = false
}

variable "existing_cosmos_resource_group" {
  type    = string
  default = ""
}

variable "existing_cosmos_name" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
