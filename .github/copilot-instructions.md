# GitHub Copilot Instructions

## Project Overview

This is a **Terraform root configuration** for provisioning Microsoft Fabric resources on Azure. It manages:

- **Azure Fabric Capacity** via the `hashicorp/azurerm` provider (`azurerm_fabric_capacity`)
- **Microsoft Fabric Workspace** via the `microsoft/fabric` provider (`fabric_workspace`)
- **Workspace inbound network policy** (`fabric_workspace_network_communication_policy`) — always applied when a workspace is created

---

## File Structure

```
provider.tf          — terraform block (required_version, required_providers) + provider configs
main_capacity.tf     — azurerm_fabric_capacity resource + moved block
main_workspace.tf    — locals, data.fabric_capacity, fabric_workspace, fabric_workspace_network_communication_policy
variables.tf         — all input variable declarations with validation blocks
outputs.tf           — fabric_capacity_id and fabric_workspace_id outputs
terraform.tfvars     — actual values (git-ignored, never commit)
terraform.tfvars.example — safe example values to commit
.terraform-docs.yml  — terraform-docs config (format: markdown table, output: README.md)
docs/
  terraform-docs-header.md  — custom header injected at the top of README.md
  images/                   — screenshots referenced in README.md
```

---

## Conventions

### Resources
- All resources use `count = var.enable_<resource> ? 1 : 0` for enable/disable toggles.
- All resource logical names use `this` (e.g. `azurerm_fabric_capacity.this`).
- Cross-provider UUID resolution: `azurerm_fabric_capacity` exposes an ARM resource ID, not a UUID. Use `data "fabric_capacity" "this"` (microsoft/fabric provider) to resolve the UUID for `fabric_workspace.capacity_id`.

### Variables
- Boolean toggles are prefixed `enable_` (e.g. `enable_fabric_capacity`, `enable_fabric_workspace`).
- Fabric Workspace variables are prefixed `fabric_workspace_` (e.g. `fabric_workspace_display_name`).
- Optional string variables default to `null`, not `""`. Use `nullable = false` on required strings.
- All variables include `validation` blocks. Add validation when adding new variables.

### Outputs
- Use `try(one(resource.this[*].attribute), null)` pattern — do not use `var.enable_x ? resource.this[0].attr : null`.

### Terraform commands
- **Always run Terraform via WSL**, not PowerShell directly:
  ```bash
  wsl -e bash -c "cd /mnt/c/DEV/temp/fabric-terraform-test && terraform <command>"
  ```

---

## Generating README

The README is **auto-generated** by `terraform-docs`. Never edit `README.md` directly — edit the header source file instead.

### Source file for the human-written content
```
docs/terraform-docs-header.md
```
This file contains: title, Features, Prerequisites, Usage, Conditional Inputs, Important Behavior, and Result sections.

### To regenerate README after any change to `.tf` files or `docs/terraform-docs-header.md`

```bash
wsl -e bash -c "cd /mnt/c/DEV/temp/fabric-terraform-test && terraform-docs ."
```

This injects updated content between the `<!-- BEGIN_TF_DOCS -->` and `<!-- END_TF_DOCS -->` markers in `README.md`.

### What gets auto-generated
- Requirements (Terraform + provider versions)
- Providers (with locked versions from `.terraform.lock.hcl`)
- Resources (with links to registry docs)
- Inputs (from `variables.tf` — descriptions, types, defaults, required flag)
- Outputs (from `outputs.tf`)

> ⚠️ Always run `terraform-docs .` after adding/changing variables, outputs, or resources.

---

## Key Behaviors to Be Aware Of

- `fabric_workspace_network_communication_policy` is **always created** when `enable_fabric_workspace = true` **and** `enable_fabric_workspace_network_policy = true` (default). Set `enable_fabric_workspace_network_policy = false` to skip it.
- The tenant-level setting **"Configure workspace-level inbound network rules"** must be enabled in the Fabric Admin Portal before `terraform apply` or the apply will fail with `InboundRestrictionNotEligible`.
- `resource_group_name` must be an **existing** resource group — this config does not create one.
- The `moved` block in `main_capacity.tf` is a one-time state migration from the original `res-0` resource name. It can be removed after all state has been migrated.

---

## Adding New Resources

1. Create a new file `main_<resource>.tf`.
2. Add corresponding variables to `variables.tf` with descriptions and validation.
3. Add outputs to `outputs.tf` using the `try(one(...), null)` pattern.
4. Update `terraform.tfvars.example` with example values.
5. Update `docs/terraform-docs-header.md` if behavior or prerequisites change.
6. Run `terraform validate` via WSL.
7. Run `terraform-docs .` via WSL to regenerate `README.md`.
