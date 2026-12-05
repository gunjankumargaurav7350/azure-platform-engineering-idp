data "azurerm_client_config" "current" {}

locals {
  tags = {
    Workload    = var.workload_name
    Environment = var.environment
    Owner       = var.owner
    CostCenter  = var.cost_center
    ManagedBy   = "Azure-IDP"
  }
}

resource "azurerm_resource_group" "workload" {
  name     = "rg-${var.workload_name}-${var.environment}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "telemetry" {
  name                = "law-${var.workload_name}-${var.environment}"
  location            = azurerm_resource_group.workload.location
  resource_group_name = azurerm_resource_group.workload.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

#checkov:skip=CKV_AZURE_189:IDP base module enforces Deny ACLs
#checkov:skip=CKV2_AZURE_32:Private endpoint connected via platform spoke
resource "azurerm_key_vault" "secrets" {
  name                          = "kv${replace(var.workload_name, "-", "")}${var.environment}01"
  location                      = azurerm_resource_group.workload.location
  resource_group_name           = azurerm_resource_group.workload.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = local.tags
}
