variable "app_service_environment_v3s" {
  description = <<EOT
Map of app_service_environment_v3s, attributes below
Required:
    - name
    - resource_group_name
    - subnet_id
Optional:
    - allow_new_private_endpoint_connections
    - dedicated_host_count
    - internal_load_balancing_mode
    - remote_debugging_enabled
    - tags
    - zone_redundant
    - cluster_setting (block):
        - name (required)
        - value (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                                   = string
    resource_group_name                    = string
    subnet_id                              = string
    allow_new_private_endpoint_connections = optional(bool)
    dedicated_host_count                   = optional(number)
    internal_load_balancing_mode           = optional(string)
    remote_debugging_enabled               = optional(bool)
    tags                                   = optional(map(string))
    zone_redundant                         = optional(bool)
    cluster_setting = optional(list(object({
      name  = string
      value = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{0,61}[0-9a-zA-Z]$", v.name))
      )
    ])
    error_message = "[from validate.AppServiceEnvironmentName: must match ^[0-9a-zA-Z][-0-9a-zA-Z]{0,61}[0-9a-zA-Z]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        can(regex("^(/[^/]+/[^/]+)+$", v.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        v.cluster_setting == null || alltrue([for item in v.cluster_setting : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        v.dedicated_host_count == null || (v.dedicated_host_count >= 2 && v.dedicated_host_count <= 2)
      )
    ])
    error_message = "must be between 2 and 2"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        v.internal_load_balancing_mode == null || (contains(["None", "Web, Publishing"], v.internal_load_balancing_mode))
      )
    ])
    error_message = "must be one of: \"None\", \"Web, Publishing\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_environment_v3s : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

