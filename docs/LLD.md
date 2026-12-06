# Low-Level Design — Azure Platform Engineering & IDP

## Parent Input Maps (`terraform/variables.tf`)
- `var.workloads`: `map(object({ address_space, subnet_prefixes, vm_size }))`

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/log_analytics` | `azurerm_log_analytics_workspace` | `id` |
| `modules/key_vault` | `azurerm_key_vault` (RBAC, purge protection) | `id`, `vault_uri` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/linux_vm` | `azurerm_network_interface`, `azurerm_linux_virtual_machine` (Ubuntu 22.04 LTS Gen2, `Standard_D2s_v5`) | `vm_id`, `private_ip_address` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant BS as Backstage
    participant P as Parent (terraform/)
    participant CH as Child Modules (5)
    BS->>P: Pass workload parameters
    P->>CH: Iterate var.workloads via for_each
```
