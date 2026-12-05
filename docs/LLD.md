# Low-Level Design — Azure Platform Engineering (IDP)

## Backstage & Terraform Interfaces
| File | Contract / Responsibility |
| :--- | :--- |
| `catalog-info.yaml` | Registers `azure-golden-path-idp` Backstage `Component` (`lifecycle: production`) |
| `templates/azure-workload/template.yaml` | `scaffolder.backstage.io/v1beta3` template dispatching `idp-self-service.yml` |
| `scripts/scaffold-workload.js` | `validate` checks Backstage YAML kinds; `scaffold` renders `.tfvars` |
| `terraform/main.tf` | Provisions `azurerm_resource_group.workload`, `azurerm_log_analytics_workspace.telemetry`, and `azurerm_key_vault.secrets` |

```mermaid
sequenceDiagram
    autonumber
    participant DEV as Developer
    participant BS as Backstage Scaffolder
    participant GH as idp-self-service.yml
    participant JS as scaffold-workload.js
    participant TF as Terraform CLI
    DEV->>BS: Submit workloadName, environment, owner, costCenter
    BS->>GH: workflow_dispatch with parameters
    GH->>JS: node scripts/scaffold-workload.js validate
    GH->>TF: fmt -check && init -backend=false && validate
    GH->>JS: node scripts/scaffold-workload.js scaffold ...
    JS-->>GH: Output generated.tfvars
```
