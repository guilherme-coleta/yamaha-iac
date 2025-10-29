variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "storage_account_name" {
  type = string
}

variable "container_name" {
  type = string
}

variable "network_isolation" {
  type    = bool
  default = false
}

variable "subnet_ids" {
  type    = list(string)
  default = []
}

variable "reuse_storage" {
  type    = bool
  default = false
}

variable "existing_storage_resource_group" {
  type    = string
  default = ""
}

variable "existing_storage_name" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
