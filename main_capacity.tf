resource "azurerm_fabric_capacity" "this" {
  count = var.enable_fabric_capacity ? 1 : 0

  lifecycle {
    precondition {
      condition     = length(var.capacity_admin_members) > 0
      error_message = "capacity_admin_members must contain at least one admin when enable_fabric_capacity is true."
    }
  }

  name                   = var.capacity_name
  location               = var.location
  resource_group_name    = var.resource_group_name
  administration_members = var.capacity_admin_members

  sku {
    name = var.capacity_sku
    tier = "Fabric"
  }
}
