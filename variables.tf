
variable "subscription_id" {
  type = string
}

variable "location" {
  type    = string
  default = "Central India"
}

variable "resource_group_name" {
  type    = string
  default = "rg-keyvault-lab"
}

variable "key_vault_name" {
  type    = string
  default = "kvchetanlab2711"
}

variable "postgres_username" {
  type    = string
  default = "pgadmin"
}

variable "postgres_password" {
  type      = string
  sensitive = true
}
