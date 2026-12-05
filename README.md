# Azure Platform Engineering & Internal Developer Platform (IDP)

Self-service **Internal Developer Platform (IDP)** setup using **Backstage Golden Path Templates**, **Standardized Azure Terraform Blueprints**, and **Self-Service GitHub Actions / Azure DevOps Pipelines**.

## Golden Path Flow
```
[ Developer Portal (Backstage Scaffolder) ]
   • Selects Environment (dev / uat / prod), Owner, CostCenter
   • Zero manual Azure Portal or IAM tickets required
                 |
                 v
[ Self-Service Workflow Dispatch / PR ]
   • Validates catalog & scaffolds tfvars
   • Enforces Key Vault RBAC, TLS 1.2+, Private Storage & Tagging
                 |
                 v
[ Golden Path Azure Workload Stack ]
   • Resource Group + Log Analytics + Key Vault + Private Storage
```

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Azure Platform Engineering & Internal Developer Platform (IDP) Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Enable self-service Azure infrastructure provisioning for product teams using Backstage Golden Path templates backed by security-hardened Terraform blueprints.

```mermaid
flowchart LR
    DEV["Application Developer"] --> BS["Backstage Portal (templates/azure-workload/template.yaml)"]
    BS --> DISP["Dispatch GitHub Actions: idp-self-service.yml"]
    DISP --> GEN["scaffold-workload.js (Generate tfvars)"]
    GEN --> TF["Golden Path Terraform Stack (RG + Log Analytics + RBAC Key Vault)"]
    TF --> READY["Compliant Azure Workload Ready"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Backstage Dispatch"] --> J1["Job 1: validate_idp (Catalog + TF Validate)"]
    J1 --> J2{"workflow_dispatch?"}
    J2 -- "Yes" --> J3["Job 2: scaffold_preview -> generated.tfvars"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `catalog-info.yaml` | Backstage Component descriptor registering the Golden Path IDP service. |
| `templates/azure-workload/template.yaml` | Backstage Scaffolder v1beta3 template collecting validated workload parameters and dispatching `idp-self-service.yml`. |
| `terraform/main.tf` | Golden Path Azure stack creating `azurerm_resource_group`, `azurerm_log_analytics_workspace`, and hardened `azurerm_key_vault` (`rbac_authorization_enabled = true`, `purge_protection_enabled = true`, `public_network_access_enabled = false`). |
| `scripts/scaffold-workload.js` | Validates Backstage YAML catalog/template structure and renders workload `.tfvars` files. |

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
