variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "openai_name" {
  type = string
}

variable "key_vault_id" {
  type = string
}

variable "chat_gpt_deployment_name" {
  type = string
}

variable "chat_gpt_model_name" {
  type = string
}

variable "chat_gpt_model_version" {
  type = string
}

variable "chat_gpt_model_capacity" {
  type = number
}

variable "embedding_deployment_name" {
  type = string
}

variable "embedding_model_name" {
  type = string
}

variable "embedding_model_version" {
  type = string
}

variable "embedding_model_capacity" {
  type = number
}

variable "network_isolation" {
  type    = bool
  default = false
}

variable "subnet_id" {
  type    = string
  default = null
}

variable "reuse_aoai" {
  type    = bool
  default = false
}

variable "existing_aoai_resource_group" {
  type    = string
  default = ""
}

variable "existing_aoai_name" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
