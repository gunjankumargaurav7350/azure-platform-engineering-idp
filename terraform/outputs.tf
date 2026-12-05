output "workload_resource_group" {
  description = "Provisioned IDP workload Resource Group."
  value       = azurerm_resource_group.workload.name
}

output "key_vault_uri" {
  description = "Key Vault URI for workload secrets."
  value       = azurerm_key_vault.secrets.vault_uri
}
