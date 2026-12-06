output "workload_resource_groups" {
  description = "Map of provisioned IDP Resource Group names."
  value       = { for k, m in module.resource_groups : k => m.name }
}

output "key_vault_uris" {
  description = "Map of Key Vault URIs."
  value       = { for k, m in module.key_vaults : k => m.vault_uri }
}

output "workload_vm_ids" {
  description = "Map of provisioned workload Linux VM IDs."
  value       = { for k, m in module.linux_vms : k => m.vm_id }
}
