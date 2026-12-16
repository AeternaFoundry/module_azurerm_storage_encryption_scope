variable "storage_encryption_scopes" {
  description = <<EOT
Map of storage_encryption_scopes, attributes below
Required:
    - name
    - source
    - storage_account_id
Optional:
    - infrastructure_encryption_required
    - key_vault_key_id
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                               = string
    source                             = string
    storage_account_id                 = string
    infrastructure_encryption_required = optional(bool)
    key_vault_key_id                   = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_encryption_scopes : (
        can(regex("^[0-9a-zA-Z]{4,63}$", v.name))
      )
    ])
    error_message = "must be alphanumeric, and between 4 to 63 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_encryption_scopes : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_encryption_scopes : (
        contains(["Microsoft.KeyVault", "Microsoft.Storage"], v.source)
      )
    ])
    error_message = "must be one of: \"Microsoft.KeyVault\", \"Microsoft.Storage\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

