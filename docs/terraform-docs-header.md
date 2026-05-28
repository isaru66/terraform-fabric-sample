# Terraform — Microsoft Fabric

Terraform root configuration for provisioning **Microsoft Fabric Capacity** and **Fabric Workspaces** on Azure.

## Features

- Deploy Azure Fabric Capacity (`azurerm_fabric_capacity`) with configurable SKU and admin members
- Deploy Microsoft Fabric Workspace (`fabric_workspace`); when a Fabric capacity is also created in the same run, the workspace is automatically assigned to that capacity
- When a workspace is created, automatically apply `fabric_workspace_network_communication_policy` to deny public inbound access and allow workspace-level private links only
- Each resource can be independently enabled or disabled via `enable_*` variables

## Prerequisites

- An existing Azure resource group to host the Fabric capacity
- Azure credentials with permission to create `azurerm_fabric_capacity` in the target subscription
- The service principal used by the `fabric` provider must be a **Fabric Capacity Administrator** to allow workspace-to-capacity assignment
- To use workspace-level private links, the tenant-level setting **"Configure workspace-level inbound network rules"** must be enabled in the [Fabric Admin Portal](https://app.fabric.microsoft.com/admin-portal) → Tenant settings

  ![Enable tenant-level workspace inbound network rule](docs/images/enable-tenant-level-to-configure-workspace-inbound-rule.png)

## Usage

1. Copy the example variables file and fill in your values:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Initialise and apply:

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

## Conditional Inputs

| Condition | Required inputs |
|---|---|
| `enable_fabric_capacity = true` | `capacity_admin_members` must contain at least one value |
| `enable_fabric_workspace = true` | `fabric_workspace_display_name` must be set |

## Important Behavior

- `resource_group_name` must refer to an **existing** Azure resource group; this configuration does not create one.
- When `enable_fabric_workspace = true` and `enable_fabric_capacity = false`, the workspace is created **without** capacity assignment (`capacity_id = null`).
- When a workspace is created and `enable_fabric_workspace_network_policy = true` (the default), `fabric_workspace_network_communication_policy` is applied with public inbound access denied. Set `enable_fabric_workspace_network_policy = false` to skip this.

  > ⚠️ **Tenant prerequisite:** The Fabric Admin Portal tenant setting **"Configure workspace-level inbound network rules"** must be enabled before `terraform apply`, otherwise the apply will fail with `InboundRestrictionNotEligible`.
  >
  > ![Enable tenant-level workspace inbound network rule](docs/images/enable-tenant-level-to-configure-workspace-inbound-rule.png)

## Cost Optimization — Fabric Capacity Reservation

By default, Fabric capacity is billed at **pay-as-you-go** rates. For production workloads, purchasing an **Azure Reservation** for 1 or 3 years can significantly reduce cost.

> 📖 [Microsoft Docs — Save costs with Microsoft Fabric capacity reservations](https://learn.microsoft.com/en-us/azure/cost-management-billing/reservations/fabric-capacity)

### How to size a reservation

Match the reservation quantity (in CUs) to your `capacity_sku`:

| `capacity_sku` | CUs to reserve |
|---|---|
| `F2` | 2 |
| `F4` | 4 |
| `F8` | 8 |
| `F16` | 16 |
| `F32` | 32 |
| `F64` | 64 |
| `F128` | 128 |

### How to purchase

1. Go to **[Azure Portal → Reservations](https://portal.azure.com/#blade/Microsoft_Azure_Reservations/ReservationsBrowseBlade)**
2. Select **+ Add → Microsoft Fabric**
3. Choose the same **region** as your `location` variable
4. Set **quantity** to match your SKU's CU count (e.g. `F64` = 64 CUs)
5. Choose a **1-year or 3-year** term and billing frequency
6. Review and **Buy now**

### Important notes

- Reservations cover **Fabric capacity usage only** — storage and networking charges are not included.
- Reservations **do not renew automatically** — enable auto-renewal in the reservation settings if needed.
- The reservation discount applies automatically to any matching `azurerm_fabric_capacity` resource in the same region and subscription — no Terraform changes required.

## Result

After a successful `terraform apply` with `enable_fabric_workspace = true`, the workspace will appear in the Microsoft Fabric portal:

![Sample workspace created from Terraform](docs/images/sample-workspace-created-from-terraform.png)

The workspace inbound networking will be set to **"Allow connections from selected networks and workspace level private links"**:

![Sample workspace inbound network setting](docs/images/sample-workspace-inbound-network.png)
