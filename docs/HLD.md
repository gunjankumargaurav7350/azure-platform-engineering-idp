# High-Level Design (HLD) — Azure Platform Engineering & Internal Developer Platform (IDP)

## 1. Objective & Scope
Enable self-service Azure infrastructure provisioning for product teams using Backstage Golden Path templates backed by security-hardened Terraform blueprints.

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Azure Platform Engineering & Internal Developer Platform (IDP) HLD &amp; Pipeline Flow" width="100%" />
</p>

```mermaid
flowchart LR
    DEV["Application Developer"] --> BS["Backstage Portal (templates/azure-workload/template.yaml)"]
    BS --> DISP["Dispatch GitHub Actions: idp-self-service.yml"]
    DISP --> GEN["scaffold-workload.js (Generate tfvars)"]
    GEN --> TF["Golden Path Terraform Stack (RG + Log Analytics + RBAC Key Vault)"]
    TF --> READY["Compliant Azure Workload Ready"]
```

## 3. Actors & System Components
- **Application Developer (Self-Service)**
- **Backstage Developer Portal**
- **Platform Engineering Team**
- **GitHub Actions Self-Service Pipeline**

## 4. Security, Identity & Trust Boundaries
- Developers only provide bounded metadata (`workloadName`, `environment`, `owner`, `costCenter`); security defaults (RBAC Key Vault, purge protection, TLS, private access) are baked into Golden Path modules.
- Backstage Scaffolder dispatches `idp-self-service.yml` via GitHub Actions rather than granting direct Portal/Subscription Contributor rights to developers.
- Every scaffolded workload carries mandatory `Workload`, `Environment`, `Owner`, and `CostCenter` tags.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Backstage Dispatch"] --> J1["Job 1: validate_idp (Catalog + TF Validate)"]
    J1 --> J2{"workflow_dispatch?"}
    J2 -- "Yes" --> J3["Job 2: scaffold_preview -> generated.tfvars"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/idp-self-service.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
