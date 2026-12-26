variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_name" {
  description = "(Required) The name of the Amazon EKS cluster to add the EKS add-on to."
  type        = string
  nullable    = false
}

variable "name" {
  description = "(Required) The name of the EKS add-on."
  type        = string
  nullable    = false
}

variable "addon_version" {
  description = "(Optional) The version of the add-on. If not provided, this is configured with default compatible version for the respective EKS cluster version."
  type        = string
  default     = null
  nullable    = true
}

variable "namespace" {
  description = "(Optional) The Kubernetes namespace in which to install the EKS add-on. If omitted, Amazon EKS uses the add-on's default namespace on creation. Changing the namespace requires replacing the add-on."
  type        = string
  default     = null
  nullable    = true
}

variable "configuration" {
  description = "(Optional) The set of configuration values for the add-on. This JSON string value must match the JSON schema derived from `describe-addon-configuration`."
  type        = string
  default     = null
  nullable    = true
}

variable "conflict_resolution_strategy_on_create" {
  description = <<EOF
  (Optional) How to resolve field value conflicts when migrating a self-managed add-on to an EKS add-on. Valid values are `NONE` and `OVERWRITE`. Defaults to `OVERWRITE`.
    `NONE` - If the self-managed version of the add-on is installed on the cluster, Amazon EKS doesn't change the value. Creation of the add-on might fail.
    `OVERWRITE` - If the self-managed version of the add-on is installed on your cluster and the Amazon EKS default value is different than the existing value, Amazon EKS changes the value to the Amazon EKS default value.
  EOF
  type        = string
  default     = "OVERWRITE"
  nullable    = false

  validation {
    condition     = contains(["NONE", "OVERWRITE"], var.conflict_resolution_strategy_on_create)
    error_message = "Valid values for `conflict_resolution_strategy_on_create` are `NONE` and `OVERWRITE`."
  }
}

variable "conflict_resolution_strategy_on_update" {
  description = <<EOF
  (Optional) How to resolve field value conflicts for an EKS add-on if you've changed a value from the EKS default value. Valid values are `NONE`, `OVERWRITE` and `PRESERVE`. Defaults to `OVERWRITE`.
    `NONE` - Amazon EKS doesn't change the value. The update might fail.
    `OVERWRITE` - Amazon EKS overwrites the changed value back to the Amazon EKS default value.
    `PRESERVE` - Amazon EKS preserves the value. If you choose this option, we recommend that you test any field and value changes on a non-production cluster before updating the add-on on the production cluster.

  EOF
  type        = string
  default     = "OVERWRITE"
  nullable    = false

  validation {
    condition     = contains(["NONE", "OVERWRITE", "PRESERVE"], var.conflict_resolution_strategy_on_update)
    error_message = "Valid values for `conflict_resolution_strategy_on_update` are `NONE`, `OVERWRITE` and `PRESERVE`."
  }
}

variable "preserve_on_delete" {
  description = <<EOF
  (Optional) Whether to preserve the created Kubernetes resources on the cluster when deleting the EKS add-on. Defaults to `false`.
  EOF
  type        = bool
  default     = false
  nullable    = false
}

variable "service_account_role" {
  description = <<EOF
  (Optional) The ARN (Amazon Resource Name) of the IAM Role to bind to the add-on's service account. The role must be assigned the IAM permissions required by the add-on. If you don't specify an existing IAM role, then the add-on uses the permissions assigned to the node IAM role.
  EOF
  type        = string
  default     = null
  nullable    = true
}

variable "pod_identity_associations" {
  description = <<EOF
  (Optional) A list of configurations for EKS Pod Identity associations for the add-on. Each block of `pod_identity_association` as defined below.
    (Required) `service_account` - The name of the Kubernetes service account to associate with the IAM role.
    (Required) `iam_role` - The ARN (Amazon Resource Name) of the IAM role to associate with the Kubernetes service account. The EKS Pod Identity agent manages credentials to assume this role for applications in the containers in the pods that use this service account.
  EOF
  type = list(object({
    service_account = string
    iam_role        = string
  }))
  default  = []
  nullable = false
}

variable "timeouts" {
  description = "(Optional) How long to wait for the EKS add-on to be created/updated/deleted."
  type = object({
    create = optional(string, "20m")
    update = optional(string, "20m")
    delete = optional(string, "40m")
  })
  default  = {}
  nullable = false
}

variable "tags" {
  description = "(Optional) A map of tags to add to all resources."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "module_tags_enabled" {
  description = "(Optional) Whether to create AWS Resource Tags for the module information."
  type        = bool
  default     = true
  nullable    = false
}


###################################################
# Resource Group
###################################################

variable "resource_group" {
  description = <<EOF
  (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.
    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.
    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.
    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`.
  EOF
  type = object({
    enabled     = optional(bool, true)
    name        = optional(string, "")
    description = optional(string, "Managed by Terraform.")
  })
  default  = {}
  nullable = false
}
