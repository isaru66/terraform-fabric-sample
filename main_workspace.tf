locals {
  capacity_display_name = coalesce(var.capacity_display_name, var.capacity_name)
}

# The azurerm_fabric_capacity resource exposes only the ARM resource ID.
# The fabric_workspace resource requires the Fabric UUID instead.
# This data source resolves the UUID by looking up the capacity display name.
data "fabric_capacity" "this" {
  count        = var.enable_fabric_workspace && var.enable_fabric_capacity ? 1 : 0
  display_name = local.capacity_display_name

  depends_on = [azurerm_fabric_capacity.this]
}

resource "fabric_workspace" "this" {
  count = var.enable_fabric_workspace ? 1 : 0

  lifecycle {
    precondition {
      condition     = var.fabric_workspace_display_name != null
      error_message = "fabric_workspace_display_name must be set when enable_fabric_workspace is true."
    }
  }

  display_name = var.fabric_workspace_display_name
  description  = var.fabric_workspace_description
  capacity_id  = var.enable_fabric_capacity ? data.fabric_capacity.this[0].id : null
}

resource "fabric_workspace_network_communication_policy" "this" {
  count = var.enable_fabric_workspace && var.enable_fabric_workspace_network_policy ? 1 : 0

  workspace_id = fabric_workspace.this[0].id

  # "Allow connections from selected networks and workspace-level private links"
  # Denying public inbound access restricts connectivity to workspace-level private links only.
  inbound = {
    public_access_rules = {
      default_action = "Deny"
    }
  }
}
