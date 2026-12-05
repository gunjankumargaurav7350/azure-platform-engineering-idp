# High-Level Design — Azure Platform Engineering (IDP)

## Why an Internal Developer Platform?
Giving every developer raw `Contributor` rights on Azure leads to inconsistent naming, missing `CostCenter` tags, and insecure public Key Vaults. Conversely, routing every request through a central DevOps queue creates bottlenecks. This IDP uses **Backstage Golden Paths** to offer fast self-service while keeping security defaults non-negotiable.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Guardrails Built Into the Golden Path
- **Restricted Developer Inputs:** Backstage only prompts for `workloadName` (`^[a-z0-9-]{3,20}$`), `environment` (`dev|uat|prod`), `owner`, and `costCenter`.
- **Zero Direct Cloud Credentials in Portal:** Backstage triggers `github:actions:dispatch` on `idp-self-service.yml`; only the runner holds Azure OIDC/Federated credentials.
- **Hardened Resource Defaults:** `terraform/main.tf` forces `rbac_authorization_enabled = true`, `purge_protection_enabled = true`, 90-day soft delete, and `public_network_access_enabled = false` on `azurerm_key_vault`.
