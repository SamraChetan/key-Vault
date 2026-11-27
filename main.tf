
# 1. Create Resource Group

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Create Azure Key Vault

resource "azurerm_key_vault" "kv" {
  name                = var.key_vault_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  tenant_id = data.azurerm_client_config.current.tenant_id

  sku_name                   = "standard"
  rbac_authorization_enabled  = true
  soft_delete_retention_days = 7

  tags = {
    Environment = "Dev"
    ManagedBy   = "Terraform"
  }
}

# 3. Give current Azure identity permission
# to create and manage secrets

resource "azurerm_role_assignment" "kv_secrets_officer" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# 4. Store PostgreSQL username

resource "azurerm_key_vault_secret" "postgres_username" {
  name         = "postgres-username"
  value        = var.postgres_username
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer
  ]
}

# 5. Store PostgreSQL password

resource "azurerm_key_vault_secret" "postgres_password" {
  name         = "postgres-password"
  value        = var.postgres_password
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_role_assignment.kv_secrets_officer
  ]
}

# 6. Retrieve password from Key Vault

data "azurerm_key_vault_secret" "retrieved_password" {
  name         = "postgres-password"
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [
    azurerm_key_vault_secret.postgres_password
  ]
}

data "azurerm_key_vault" "existing" {
  name                = "kvchetanlab2711"
  resource_group_name = "rg-keyvault-lab"
}

data "azurerm_key_vault_secret" "password" {
  name         = "postgres-password"
  key_vault_id = data.azurerm_key_vault.existing.id
}

output "retrieved_password" {
  value     = data.azurerm_key_vault_secret.password.value
  sensitive = true
}