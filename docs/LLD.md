# Low-Level Design (LLD) — Azure Platform Engineering & Internal Developer Platform (IDP)

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `catalog-info.yaml` | Backstage Component descriptor registering the Golden Path IDP service. |
| `templates/azure-workload/template.yaml` | Backstage Scaffolder v1beta3 template collecting validated workload parameters and dispatching `idp-self-service.yml`. |
| `terraform/main.tf` | Golden Path Azure stack creating `azurerm_resource_group`, `azurerm_log_analytics_workspace`, and hardened `azurerm_key_vault` (`rbac_authorization_enabled = true`, `purge_protection_enabled = true`, `public_network_access_enabled = false`). |
| `scripts/scaffold-workload.js` | Validates Backstage YAML catalog/template structure and renders workload `.tfvars` files. |

## 2. Detailed Execution Sequence (LLD)
```mermaid
sequenceDiagram
    autonumber
    participant DEV as Developer
    participant BS as Backstage Scaffolder
    participant GH as idp-self-service.yml
    participant JS as scaffold-workload.js
    participant TF as Golden Path Terraform
    DEV->>BS: Fill workloadName, environment, owner, costCenter
    BS->>GH: github:actions:dispatch workflow_dispatch
    GH->>JS: node scripts/scaffold-workload.js validate
    GH->>TF: terraform fmt -check && init -backend=false && validate
    GH->>JS: node scripts/scaffold-workload.js scaffold <inputs>
    JS-->>GH: Emit generated.tfvars for deployment
```

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup Node/TF | Fails build immediately on non-zero exit code |
| Stage 2 | scaffold-workload.js validate | Fails build immediately on non-zero exit code |
| Stage 3 | TF fmt -check & validate | Fails build immediately on non-zero exit code |
| Stage 4 | Dispatch Scaffold Preview | Fails build immediately on non-zero exit code |
| Stage 5 | Golden Path Output | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/idp-self-service.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
