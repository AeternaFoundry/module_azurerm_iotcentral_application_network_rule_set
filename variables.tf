variable "iotcentral_application_network_rule_sets" {
  description = <<EOT
Map of iotcentral_application_network_rule_sets, attributes below
Required:
    - iotcentral_application_id
Optional:
    - apply_to_device
    - default_action
    - ip_rule (block):
        - ip_mask (required)
        - name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    iotcentral_application_id = string
    apply_to_device           = optional(bool)
    default_action            = optional(string)
    ip_rule = optional(list(object({
      ip_mask = string
      name    = string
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
      for k, v in var.iotcentral_application_network_rule_sets : (
        can(regex("^(/[^/]+/[^/]+)+$", v.iotcentral_application_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.iotcentral_application_network_rule_sets : (
        v.default_action == null || (contains(["Allow", "Deny"], v.default_action))
      )
    ])
    error_message = "must be one of: \"Allow\", \"Deny\""
  }
  validation {
    condition = alltrue([
      for k, v in var.iotcentral_application_network_rule_sets : (
        v.ip_rule == null || alltrue([for item in v.ip_rule : (can(regex("^[0-9a-zA-Z-:.+%_#*?!(),=@;']{1,128}$", item.name)))])
      )
    ])
    error_message = "[from iothubValidate.IoTHubIpRuleName: must match ^[0-9a-zA-Z-:.+%_#*?!(),=@;']{1,128}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iotcentral_application_network_rule_sets : (
        v.ip_rule == null || alltrue([for item in v.ip_rule : (can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", item.ip_mask)))])
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
}

