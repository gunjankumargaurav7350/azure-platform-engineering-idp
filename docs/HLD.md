# High-Level Design — Azure Platform Engineering & IDP

## Overview
Backstage Golden Path self-service provisioning driven by a Parent-Child Terraform blueprint iterating over `var.workloads` (`map(object(...))`).

## Parent & Child Module Architecture
The root `terraform/` directory acts strictly as the **Parent (Composition) Layer**, iterating over typed `map(object(...))` input variables using `for_each` to invoke focused **Child Modules** under `terraform/modules/`.

```mermaid
flowchart LR
    BS["Backstage Portal"] --> DISP["idp-self-service.yml"]
    DISP --> P["Parent (terraform/)"]
    P -->|"for_each = var.workloads"| RG["modules/resource_group"]
    P -->|"for_each = var.workloads"| KV["modules/key_vault"]
    P -->|"for_each = var.workloads"| VM["modules/linux_vm"]
```

## Why Parent/Child Modules with `for_each` + `map`?
1. **No Index-Shift Destruction:** Unlike `count`, removing a middle key from a `map(object(...))` only destroys that specific resource key without cascading replacements across sibling resources.
2. **Clear Ownership Boundaries:** Child modules own single-domain Azure resources and validation constraints, while the Parent layer wires cross-module dependencies (e.g., passing `module.resource_groups[each.value.rg_key].name` or `module.networks[each.value.vnet_key].subnet_ids`).
3. **Cross-Region VM Image Safety:** Where Linux VMs are provisioned, child module `modules/linux_vm` uses the verified multi-region Marketplace image `Canonical / 0001-com-ubuntu-server-jammy / 22_04-lts-gen2 / latest` on `Standard_D2s_v5`, ensuring availability across regions regardless of cost tier.
