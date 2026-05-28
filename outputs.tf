output "fabric_capacity_id" {
  description = "Resource ID of the Fabric capacity. Null when enable_fabric_capacity is false."
  value       = try(one(azurerm_fabric_capacity.this[*].id), null)
}

output "fabric_workspace_id" {
  description = "ID of the Fabric workspace. Null when enable_fabric_workspace is false."
  value       = try(one(fabric_workspace.this[*].id), null)
}
