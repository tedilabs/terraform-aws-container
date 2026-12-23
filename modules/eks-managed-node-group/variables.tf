variable "region" {
  description = "(Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region."
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_name" {
  description = "(Required) The name of the EKS cluster."
  type        = string
  nullable    = false
}

variable "name" {
  description = "(Required) The name of the EKS managed node group."
  type        = string
  nullable    = false
}

variable "node_role" {
  description = "(Required) The ARN of the IAM role for the EC2 nodes. You can use the `default_node_role.arn` output of the `eks-cluster` module when its default node role is enabled."
  type        = string
  nullable    = false

  validation {
    condition = try(
      provider::aws::arn_parse(var.node_role).service == "iam" &&
      can(regex("^role/.+$", provider::aws::arn_parse(var.node_role).resource)),
      false,
    )
    error_message = "The `node_role` must be an IAM role ARN."
  }
}

variable "subnets" {
  description = "(Required) A list of subnet IDs in which to launch the nodes."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.subnets) > 0
    error_message = "Specify at least one subnet."
  }
}

variable "min_size" {
  description = "(Required) The minimum number of nodes in the node group. Set to `0` to allow scaling to zero."
  type        = number
  nullable    = false

  validation {
    condition     = var.min_size >= 0 && floor(var.min_size) == var.min_size
    error_message = "The `min_size` must be a non-negative integer."
  }
}

variable "max_size" {
  description = "(Required) The maximum number of nodes in the node group."
  type        = number
  nullable    = false

  validation {
    condition     = var.max_size >= 1 && var.max_size >= var.min_size && floor(var.max_size) == var.max_size
    error_message = "The `max_size` must be a positive integer greater than or equal to `min_size`."
  }
}

variable "desired_size" {
  description = "(Optional) The initial number of nodes. Defaults to `min_size`. Terraform ignores changes to the desired size after creation so that Cluster Autoscaler can adjust it."
  type        = number
  default     = null
  nullable    = true

  validation {
    condition = var.desired_size == null || (
      var.desired_size >= var.min_size && var.desired_size <= var.max_size &&
      floor(var.desired_size) == var.desired_size
    )
    error_message = "The `desired_size` must be an integer between `min_size` and `max_size`."
  }
}

variable "capacity_type" {
  description = "(Optional) The type of capacity for the node group. Valid values are `ON_DEMAND`, `SPOT` and `CAPACITY_BLOCK`. For `CAPACITY_BLOCK`, specify the reservation and instance type in the launch template. Defaults to `ON_DEMAND`."
  type        = string
  default     = "ON_DEMAND"
  nullable    = false

  validation {
    condition     = contains(["ON_DEMAND", "SPOT", "CAPACITY_BLOCK"], var.capacity_type)
    error_message = "Valid values for `capacity_type` are `ON_DEMAND`, `SPOT` and `CAPACITY_BLOCK`."
  }
  validation {
    condition     = var.capacity_type != "CAPACITY_BLOCK" || (var.launch_template != null && var.instance_types == null)
    error_message = "For `CAPACITY_BLOCK`, supply a launch template targeting the reservation and omit `instance_types`."
  }
}

variable "instance_types" {
  description = "(Optional) A list of up to 20 EC2 instance types. Omit this if the launch template specifies an instance type. EKS uses `t3.medium` if neither specifies a type."
  type        = list(string)
  default     = null
  nullable    = true

  validation {
    condition     = var.instance_types == null || length(var.instance_types) <= 20
    error_message = "Specify at most 20 instance types."
  }
}

variable "ami_type" {
  description = "(Optional) The type of EKS optimized AMI to use, such as `AL2023_x86_64_STANDARD` or `AL2023_ARM_64_STANDARD`. Omit this when the launch template specifies a custom AMI."
  type        = string
  default     = null
  nullable    = true
}

variable "root_volume_size" {
  description = "(Optional) The root volume size in GiB. EKS defaults to 50 GiB for Windows and 20 GiB for Linux and Bottlerocket. With a launch template, configure the volume in the template."
  type        = number
  default     = null
  nullable    = true

  validation {
    condition     = var.root_volume_size == null || var.launch_template == null
    error_message = "The `root_volume_size` conflicts with `launch_template`."
  }
}

variable "launch_template" {
  description = <<EOF
  (Optional) The EC2 launch template for the node group. Specify exactly one of `id` or `name`. When using a custom AMI, omit `ami_type`, `ami_release_version` and `kubernetes_version`.
    (Optional) `id` - The ID of the launch template.
    (Optional) `name` - The name of the launch template.
    (Required) `version` - The numeric version of the launch template. Use the template's `latest_version` or `default_version` output to track changes.
  EOF
  type = object({
    id      = optional(string)
    name    = optional(string)
    version = number
  })
  default  = null
  nullable = true

  validation {
    condition     = var.launch_template == null || (var.launch_template.id != null) != (var.launch_template.name != null)
    error_message = "Specify exactly one of `launch_template.id` or `launch_template.name`."
  }
  validation {
    condition     = var.launch_template == null || (var.launch_template.version >= 1 && floor(var.launch_template.version) == var.launch_template.version)
    error_message = "The `launch_template.version` must be a positive integer."
  }
}

variable "remote_access" {
  description = <<EOF
  (Optional) Remote access to the nodes over SSH or RDP. Disabled by default. Conflicts with `launch_template`.
    (Required) `ssh_key` - The name of the EC2 key pair.
    (Required) `source_security_groups` - A set of security group IDs allowed to access the nodes. Specify at least one to restrict access.
  EOF
  type = object({
    ssh_key                = string
    source_security_groups = set(string)
  })
  default  = null
  nullable = true

  validation {
    condition     = var.remote_access == null || var.launch_template == null
    error_message = "The `remote_access` configuration conflicts with `launch_template`."
  }
  validation {
    condition     = var.remote_access == null || length(compact(var.remote_access.source_security_groups)) > 0
    error_message = "Specify at least one source security group to restrict remote access."
  }
}

variable "kubernetes_version" {
  description = "(Optional) The Kubernetes version for the nodes. Defaults to the cluster version at creation. Omit this when the launch template specifies a custom AMI."
  type        = string
  default     = null
  nullable    = true
}

variable "ami_release_version" {
  description = "(Optional) The release version of the EKS optimized AMI. Defaults to the latest release for the Kubernetes version at creation. Omit this when the launch template specifies a custom AMI."
  type        = string
  default     = null
  nullable    = true
}

variable "upgrade_policy" {
  description = <<EOF
  (Optional) A configuration for rolling node group upgrades. Specify at most one of `max_unavailable` or `max_unavailable_percentage`.
    (Optional) `strategy` - The order in which EKS replaces nodes. `DEFAULT` launches new nodes first. `MINIMAL` terminates old nodes first. Defaults to `DEFAULT`.
    (Optional) `max_unavailable` - The number of nodes that can be unavailable during an update, from 1 to 100. Defaults to `1` when no percentage is specified.
    (Optional) `max_unavailable_percentage` - The percentage of nodes that can be unavailable during an update, from 1 to 100.
    (Optional) `force_upgrade` - Whether to force an update when a Pod Disruption Budget prevents draining a node. Defaults to `false`.
  EOF
  type = object({
    strategy                   = optional(string, "DEFAULT")
    max_unavailable            = optional(number)
    max_unavailable_percentage = optional(number)
    force_upgrade              = optional(bool, false)
  })
  default  = {}
  nullable = false

  validation {
    condition     = contains(["DEFAULT", "MINIMAL"], var.upgrade_policy.strategy)
    error_message = "Valid values for `upgrade_policy.strategy` are `DEFAULT` and `MINIMAL`."
  }
  validation {
    condition     = var.upgrade_policy.max_unavailable == null || var.upgrade_policy.max_unavailable_percentage == null
    error_message = "Specify at most one of `upgrade_policy.max_unavailable` or `upgrade_policy.max_unavailable_percentage`."
  }
  validation {
    condition = alltrue([
      for limit in [var.upgrade_policy.max_unavailable, var.upgrade_policy.max_unavailable_percentage] :
      limit == null || (limit >= 1 && limit <= 100 && floor(limit) == limit)
    ])
    error_message = "Upgrade limits must be integers between 1 and 100."
  }
}

variable "node_auto_repair_enabled" {
  description = "(Optional) Whether EKS automatically repairs unhealthy nodes. Defaults to `false`."
  type        = bool
  default     = false
  nullable    = false
}

variable "node_labels" {
  description = "(Optional) A map of Kubernetes labels to apply to nodes through the EKS API."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "node_taints" {
  description = <<EOF
  (Optional) A list of Kubernetes taints to apply to nodes through the EKS API. Each item of `node_taints` is defined below.
    (Required) `key` - The key of the taint.
    (Optional) `value` - The value of the taint.
    (Required) `effect` - The effect of the taint. Valid values are `NO_SCHEDULE`, `PREFER_NO_SCHEDULE` and `NO_EXECUTE`.
  EOF
  type = list(object({
    key    = string
    value  = optional(string)
    effect = string
  }))
  default  = []
  nullable = false

  validation {
    condition = alltrue([
      for taint in var.node_taints :
      contains(["NO_SCHEDULE", "PREFER_NO_SCHEDULE", "NO_EXECUTE"], taint.effect)
    ])
    error_message = "Valid values for `effect` are `NO_SCHEDULE`, `PREFER_NO_SCHEDULE` and `NO_EXECUTE`."
  }
}

variable "timeouts" {
  description = "(Optional) How long to wait for the EKS managed node group to be created, updated or deleted."
  type = object({
    create = optional(string, "60m")
    update = optional(string, "60m")
    delete = optional(string, "60m")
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
    (Optional) `name` - A unique name for the resource group in this region. Defaults to a name generated from the package, module and instance names.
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
