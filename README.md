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
