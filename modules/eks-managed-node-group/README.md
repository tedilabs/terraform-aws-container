# eks-managed-node-group

This module creates following resources.

- `aws_eks_node_group`

## Usage

This example uses an [EKS cluster](../eks-cluster) with `default_node_role.enabled` set to `true`. You can also supply an existing [node IAM role](https://docs.aws.amazon.com/eks/latest/userguide/create-node-role.html) ARN. Ensure the role's policies remain attached until EKS finishes deleting the node group.

If you use the Amazon VPC CNI, grant its permissions to the `aws-node` service account through EKS Pod Identity or IRSA, or attach the appropriate CNI policy to the node role.

```hcl
module "workers" {
  source = "tedilabs/container/aws//modules/eks-managed-node-group"

  cluster_name = module.cluster.name
  name         = "workers"
  node_role    = module.cluster.default_node_role.arn
  subnets      = var.private_subnets

  min_size       = 1
  max_size       = 5
  instance_types = ["m6i.large"]

  depends_on = [module.cluster]
}
```

- `desired_size` sets the initial node count and defaults to `min_size`. After creation, Terraform manages the bounds and ignores changes to the desired count so Cluster Autoscaler can adjust it. Before tightening the bounds, move the live desired count into the new range. Widen the bounds first if the ranges do not overlap.
- EKS does not propagate node group tags to EC2 instances or volumes. Set tag specifications in a [launch template](https://docs.aws.amazon.com/eks/latest/userguide/launch-templates.html) to tag those resources.
- Changing a setting that requires replacement deletes the named group before recreating it. To migrate workloads first, create a second node group under a different name.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.26 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.26 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | tedilabs/misc/aws//modules/resource-group | ~> 0.13.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_eks_node_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_node_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | (Required) The name of the EKS cluster. | `string` | n/a | yes |
| <a name="input_max_size"></a> [max\_size](#input\_max\_size) | (Required) The maximum number of nodes in the node group. | `number` | n/a | yes |
| <a name="input_min_size"></a> [min\_size](#input\_min\_size) | (Required) The minimum number of nodes in the node group. Set to `0` to allow scaling to zero. | `number` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | (Required) The name of the EKS managed node group. | `string` | n/a | yes |
| <a name="input_node_role"></a> [node\_role](#input\_node\_role) | (Required) The ARN of the IAM role for the EC2 nodes. You can use the `default_node_role.arn` output of the `eks-cluster` module when its default node role is enabled. | `string` | n/a | yes |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | (Required) A list of subnet IDs in which to launch the nodes. | `list(string)` | n/a | yes |
| <a name="input_ami_release_version"></a> [ami\_release\_version](#input\_ami\_release\_version) | (Optional) The release version of the EKS optimized AMI. Defaults to the latest release for the Kubernetes version at creation. Omit this when the launch template specifies a custom AMI. | `string` | `null` | no |
| <a name="input_ami_type"></a> [ami\_type](#input\_ami\_type) | (Optional) The type of EKS optimized AMI to use, such as `AL2023_x86_64_STANDARD` or `AL2023_ARM_64_STANDARD`. Omit this when the launch template specifies a custom AMI. | `string` | `null` | no |
| <a name="input_capacity_type"></a> [capacity\_type](#input\_capacity\_type) | (Optional) The type of capacity for the node group. Valid values are `ON_DEMAND`, `SPOT` and `CAPACITY_BLOCK`. For `CAPACITY_BLOCK`, specify the reservation and instance type in the launch template. Defaults to `ON_DEMAND`. | `string` | `"ON_DEMAND"` | no |
| <a name="input_desired_size"></a> [desired\_size](#input\_desired\_size) | (Optional) The initial number of nodes. Defaults to `min_size`. Terraform ignores changes to the desired size after creation so that Cluster Autoscaler can adjust it. | `number` | `null` | no |
| <a name="input_instance_types"></a> [instance\_types](#input\_instance\_types) | (Optional) A list of up to 20 EC2 instance types. Omit this if the launch template specifies an instance type. EKS uses `t3.medium` if neither specifies a type. | `list(string)` | `null` | no |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | (Optional) The Kubernetes version for the nodes. Defaults to the cluster version at creation. Omit this when the launch template specifies a custom AMI. | `string` | `null` | no |
| <a name="input_launch_template"></a> [launch\_template](#input\_launch\_template) | (Optional) The EC2 launch template for the node group. Specify exactly one of `id` or `name`. When using a custom AMI, omit `ami_type`, `ami_release_version` and `kubernetes_version`.<br/>    (Optional) `id` - The ID of the launch template.<br/>    (Optional) `name` - The name of the launch template.<br/>    (Required) `version` - The numeric version of the launch template. Use the template's `latest_version` or `default_version` output to track changes. | <pre>object({<br/>    id      = optional(string)<br/>    name    = optional(string)<br/>    version = number<br/>  })</pre> | `null` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_node_auto_repair_enabled"></a> [node\_auto\_repair\_enabled](#input\_node\_auto\_repair\_enabled) | (Optional) Whether EKS automatically repairs unhealthy nodes. Defaults to `false`. | `bool` | `false` | no |
| <a name="input_node_labels"></a> [node\_labels](#input\_node\_labels) | (Optional) A map of Kubernetes labels to apply to nodes through the EKS API. | `map(string)` | `{}` | no |
| <a name="input_node_taints"></a> [node\_taints](#input\_node\_taints) | (Optional) A list of Kubernetes taints to apply to nodes through the EKS API. Each item of `node_taints` is defined below.<br/>    (Required) `key` - The key of the taint.<br/>    (Optional) `value` - The value of the taint.<br/>    (Required) `effect` - The effect of the taint. Valid values are `NO_SCHEDULE`, `PREFER_NO_SCHEDULE` and `NO_EXECUTE`. | <pre>list(object({<br/>    key    = string<br/>    value  = optional(string)<br/>    effect = string<br/>  }))</pre> | `[]` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_remote_access"></a> [remote\_access](#input\_remote\_access) | (Optional) Remote access to the nodes over SSH or RDP. Disabled by default. Conflicts with `launch_template`.<br/>    (Required) `ssh_key` - The name of the EC2 key pair.<br/>    (Required) `source_security_groups` - A set of security group IDs allowed to access the nodes. Specify at least one to restrict access. | <pre>object({<br/>    ssh_key                = string<br/>    source_security_groups = set(string)<br/>  })</pre> | `null` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - A unique name for the resource group in this region. Defaults to a name generated from the package, module and instance names.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_root_volume_size"></a> [root\_volume\_size](#input\_root\_volume\_size) | (Optional) The root volume size in GiB. EKS defaults to 50 GiB for Windows and 20 GiB for Linux and Bottlerocket. With a launch template, configure the volume in the template. | `number` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_timeouts"></a> [timeouts](#input\_timeouts) | (Optional) How long to wait for the EKS managed node group to be created, updated or deleted. | <pre>object({<br/>    create = optional(string, "60m")<br/>    update = optional(string, "60m")<br/>    delete = optional(string, "60m")<br/>  })</pre> | `{}` | no |
| <a name="input_upgrade_policy"></a> [upgrade\_policy](#input\_upgrade\_policy) | (Optional) A configuration for rolling node group upgrades. Specify at most one of `max_unavailable` or `max_unavailable_percentage`.<br/>    (Optional) `strategy` - The order in which EKS replaces nodes. `DEFAULT` launches new nodes first. `MINIMAL` terminates old nodes first. Defaults to `DEFAULT`.<br/>    (Optional) `max_unavailable` - The number of nodes that can be unavailable during an update, from 1 to 100. Defaults to `1` when no percentage is specified.<br/>    (Optional) `max_unavailable_percentage` - The percentage of nodes that can be unavailable during an update, from 1 to 100.<br/>    (Optional) `force_upgrade` - Whether to force an update when a Pod Disruption Budget prevents draining a node. Defaults to `false`. | <pre>object({<br/>    strategy                   = optional(string, "DEFAULT")<br/>    max_unavailable            = optional(number)<br/>    max_unavailable_percentage = optional(number)<br/>    force_upgrade              = optional(bool, false)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ami_release_version"></a> [ami\_release\_version](#output\_ami\_release\_version) | The AMI release version or custom AMI ID reported by EKS. |
| <a name="output_ami_type"></a> [ami\_type](#output\_ami\_type) | The type of AMI used by the nodes. |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the EKS managed node group. |
| <a name="output_asg_names"></a> [asg\_names](#output\_asg\_names) | The names of the Auto Scaling groups managed by EKS. |
| <a name="output_capacity_type"></a> [capacity\_type](#output\_capacity\_type) | The type of capacity for the node group. |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | The name of the EKS cluster. |
| <a name="output_desired_size"></a> [desired\_size](#output\_desired\_size) | The current desired number of nodes reported by EKS. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the EKS managed node group. |
| <a name="output_instance_types"></a> [instance\_types](#output\_instance\_types) | The EC2 instance types reported by EKS for the node group. |
| <a name="output_kubernetes_version"></a> [kubernetes\_version](#output\_kubernetes\_version) | The Kubernetes version of the nodes. |
| <a name="output_launch_template"></a> [launch\_template](#output\_launch\_template) | The EC2 launch template associated with the node group. |
| <a name="output_max_size"></a> [max\_size](#output\_max\_size) | The maximum number of nodes in the node group. |
| <a name="output_min_size"></a> [min\_size](#output\_min\_size) | The minimum number of nodes in the node group. |
| <a name="output_name"></a> [name](#output\_name) | The name of the EKS managed node group. |
| <a name="output_node_auto_repair_enabled"></a> [node\_auto\_repair\_enabled](#output\_node\_auto\_repair\_enabled) | Whether EKS automatically repairs unhealthy nodes. |
| <a name="output_node_labels"></a> [node\_labels](#output\_node\_labels) | The Kubernetes labels managed through the EKS API. |
| <a name="output_node_role"></a> [node\_role](#output\_node\_role) | The ARN of the IAM role for the EC2 nodes. |
| <a name="output_node_taints"></a> [node\_taints](#output\_node\_taints) | The Kubernetes taints managed through the EKS API. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region of the managed node group. |
| <a name="output_remote_access_security_group"></a> [remote\_access\_security\_group](#output\_remote\_access\_security\_group) | The ID of the security group that EKS creates for remote access. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_root_volume_size"></a> [root\_volume\_size](#output\_root\_volume\_size) | The root volume size in GiB reported by EKS. |
| <a name="output_status"></a> [status](#output\_status) | The status of the EKS managed node group. |
| <a name="output_subnets"></a> [subnets](#output\_subnets) | The IDs of the subnets in which EKS launches the nodes. |
| <a name="output_upgrade_policy"></a> [upgrade\_policy](#output\_upgrade\_policy) | The rolling upgrade policy of the node group. |
<!-- END_TF_DOCS -->
