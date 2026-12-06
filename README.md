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

## Step-by-Step Execution Guide

### Prerequisites
- **Node.js** `20+`
- **Terraform** `>= 1.6.0`
- **Azure CLI** (`az`) authenticated to your subscription (for plan/apply)

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/azure-platform-engineering-idp.git
   cd azure-platform-engineering-idp
   ```

2. **Validate the Backstage Golden Path catalog and template metadata**
   ```bash
   node --check scripts/scaffold-workload.js
   node scripts/scaffold-workload.js validate
   ```

3. **Generate workload `tfvars` using the Golden Path scaffolder**
   ```bash
   node scripts/scaffold-workload.js scaffold payments prod team-payments CC-4100 > terraform/workload.auto.tfvars
   ```

4. **Format, initialize, and validate Parent + Child Terraform modules**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

5. **Provision the scaffolded IDP workload stack in Azure**
   ```bash
   az login
   terraform -chdir=terraform plan -out=tfplan
   terraform -chdir=terraform apply tfplan
   ```

6. **Run Self-Service CI/CD & Teardown**
   - **GitHub Actions:** [.github/workflows/idp-self-service.yml](./.github/workflows/idp-self-service.yml) (supports manual `workflow_dispatch` inputs).
   - **Azure DevOps:** [azure-pipelines.yml](./azure-pipelines.yml).
   - Teardown: `terraform -chdir=terraform destroy`.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`key_vault`, `linux_vm`, `log_analytics`, `network`, `resource_group`). Compute workloads under `modules/linux_vm` default to `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5` for consistent multi-region image availability.

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
