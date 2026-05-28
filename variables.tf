variable "location" {
  description = "Azure region where the Fabric capacity will be deployed."
  type        = string
  default     = "southeastasia"
  nullable    = false

  validation {
    condition     = trimspace(var.location) != ""
    error_message = "location must not be empty."
  }
}

variable "resource_group_name" {
  description = "Name of an existing Azure resource group for the Fabric capacity."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "resource_group_name must not be empty."
  }
}

# ---------------------------------------------------------------------------
# Fabric Capacity
# ---------------------------------------------------------------------------

variable "enable_fabric_capacity" {
  description = "Set to true to create the Azure Fabric Capacity resource."
  type        = bool
  default     = true
  nullable    = false
}

variable "capacity_name" {
  description = "Name of the Fabric capacity Azure resource."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.capacity_name) != ""
    error_message = "capacity_name must not be empty."
  }
}

variable "capacity_display_name" {
  description = "Display name of the Fabric capacity as shown in the Microsoft Fabric portal. Used to resolve the Fabric capacity UUID for workspace assignment. Defaults to capacity_name if not set."
  type        = string
  default     = null

  validation {
    condition     = var.capacity_display_name == null || trimspace(var.capacity_display_name) != ""
    error_message = "capacity_display_name must be null or a non-empty string."
  }
}

variable "capacity_sku" {
  description = "SKU name for the Fabric capacity (e.g. F2, F4, F8, F16, ...)."
  type        = string
  default     = "F4"
  nullable    = false

  validation {
    condition     = can(regex("^F[0-9]+$", var.capacity_sku))
    error_message = "capacity_sku must be a Fabric F-SKU such as F2, F4, F8, F16, F32, etc."
  }
}

variable "capacity_admin_members" {
  description = "List of UPNs or object IDs to assign as Fabric capacity administrators. Required and must be non-empty when enable_fabric_capacity is true."
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for v in var.capacity_admin_members : v != null && trimspace(v) != ""])
    error_message = "capacity_admin_members cannot contain null or empty values."
  }
}

# ---------------------------------------------------------------------------
# Fabric Workspace
# ---------------------------------------------------------------------------

variable "enable_fabric_workspace" {
  description = "Set to true to create a Microsoft Fabric workspace."
  type        = bool
  default     = false
  nullable    = false
}

variable "fabric_workspace_display_name" {
  description = "Display name of the Fabric workspace. Required when enable_fabric_workspace is true."
  type        = string
  default     = null

  validation {
    condition     = var.fabric_workspace_display_name == null || trimspace(var.fabric_workspace_display_name) != ""
    error_message = "fabric_workspace_display_name must be null or a non-empty string."
  }
}

variable "enable_fabric_workspace_network_policy" {
  description = "Set to true to apply fabric_workspace_network_communication_policy (deny public inbound access, allow workspace-level private links only). Requires enable_fabric_workspace = true."
  type        = bool
  default     = true
  nullable    = false
}

variable "fabric_workspace_description" {
  description = "Optional description for the Fabric workspace."
  type        = string
  default     = null
}