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

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.workloads

  name     = "rg-${var.workload_name}-${each.key}-${var.environment}"
  location = var.location
  tags     = local.tags
}

module "log_analytics" {
  source   = "./modules/log_analytics"
  for_each = var.workloads

  name                = "law-${var.workload_name}-${each.key}-${var.environment}"
  location            = module.resource_groups[each.key].location
  resource_group_name = module.resource_groups[each.key].name
  tags                = local.tags
}

module "key_vaults" {
  source   = "./modules/key_vault"
  for_each = var.workloads

  name                = "kv${replace(var.workload_name, "-", "")}${each.key}${var.environment}"
  location            = module.resource_groups[each.key].location
  resource_group_name = module.resource_groups[each.key].name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = local.tags
}

module "networks" {
  source   = "./modules/network"
  for_each = var.workloads

  vnet_name           = "vnet-${var.workload_name}-${each.key}-${var.environment}"
  location            = module.resource_groups[each.key].location
  resource_group_name = module.resource_groups[each.key].name
  address_space       = each.value.address_space
  subnets = {
    "snet-app" = { address_prefixes = each.value.subnet_prefixes }
  }
  tags = local.tags
}

module "linux_vms" {
  source   = "./modules/linux_vm"
  for_each = var.workloads

  vm_name             = "vm-${var.workload_name}-${each.key}-${var.environment}"
  location            = module.resource_groups[each.key].location
  resource_group_name = module.resource_groups[each.key].name
  subnet_id           = module.networks[each.key].subnet_ids["snet-app"]
  size                = each.value.vm_size
  tags                = local.tags
}
