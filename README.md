# Azure Platform Engineering & Internal Developer Platform (IDP)

Golden Path self-service setup using **Backstage** (`catalog-info.yaml` + Scaffolder `template.yaml`) backed by opinionated Azure Terraform blueprints.

Instead of opening Jira tickets for every new Resource Group, Key Vault, or Log Analytics workspace, application teams pick their workload name, environment, owner, and cost center in Backstage. The platform pipeline validates the request and scaffolds compliant Terraform variables with RBAC, TLS, purge protection, and private network defaults baked in.

## Repository Layout

```text
.
├── .github/workflows/idp-self-service.yml
├── azure-pipelines.yml
├── catalog-info.yaml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── scripts/
│   └── scaffold-workload.js
├── templates/azure-workload/
│   └── template.yaml
└── terraform/
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── key_vault/
    │   ├── linux_vm/
    │   ├── log_analytics/
    │   ├── network/
    │   └── resource_group/
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    DEV["Developer"] --> BS["Backstage Portal (template.yaml)"]
    BS --> DISP["Dispatch idp-self-service.yml"]
    DISP --> VAL["Validate Catalog + Golden Path HCL"]
    VAL --> SCF["scaffold-workload.js -> generated.tfvars"]
    SCF --> AZ["Compliant Azure RG + LAW + Key Vault"]
```

## Running Locally

```powershell
# Validate Backstage catalog/template and Golden Path Terraform
node scripts/scaffold-workload.js validate
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate

# Preview generated tfvars for a workload
node scripts/scaffold-workload.js scaffold payments prod team-payments CC-4010
```

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`key_vault`, `linux_vm`, `log_analytics`, `network`, `resource_group`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
