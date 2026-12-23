output "region" {
  description = "The AWS region of the managed node group."
  value       = aws_eks_node_group.this.region
}

output "cluster_name" {
  description = "The name of the EKS cluster."
  value       = aws_eks_node_group.this.cluster_name
}

output "name" {
  description = "The name of the EKS managed node group."
  value       = aws_eks_node_group.this.node_group_name
}

output "id" {
  description = "The ID of the EKS managed node group."
  value       = aws_eks_node_group.this.id
}

output "arn" {
  description = "The ARN of the EKS managed node group."
  value       = aws_eks_node_group.this.arn
}

output "status" {
  description = "The status of the EKS managed node group."
  value       = aws_eks_node_group.this.status
}

output "node_role" {
  description = "The ARN of the IAM role for the EC2 nodes."
  value       = aws_eks_node_group.this.node_role_arn
}

output "subnets" {
  description = "The IDs of the subnets in which EKS launches the nodes."
  value       = aws_eks_node_group.this.subnet_ids
}

output "min_size" {
  description = "The minimum number of nodes in the node group."
  value       = aws_eks_node_group.this.scaling_config[0].min_size
}

output "max_size" {
  description = "The maximum number of nodes in the node group."
  value       = aws_eks_node_group.this.scaling_config[0].max_size
}

output "desired_size" {
  description = "The current desired number of nodes reported by EKS."
  value       = aws_eks_node_group.this.scaling_config[0].desired_size
}

output "capacity_type" {
  description = "The type of capacity for the node group."
  value       = aws_eks_node_group.this.capacity_type
}

output "instance_types" {
  description = "The EC2 instance types reported by EKS for the node group."
  value       = aws_eks_node_group.this.instance_types
}

output "ami_type" {
  description = "The type of AMI used by the nodes."
  value       = aws_eks_node_group.this.ami_type
}

output "root_volume_size" {
  description = "The root volume size in GiB reported by EKS."
  value       = aws_eks_node_group.this.disk_size
}

output "launch_template" {
  description = "The EC2 launch template associated with the node group."
  value       = one(aws_eks_node_group.this.launch_template)
}

output "kubernetes_version" {
  description = "The Kubernetes version of the nodes."
  value       = aws_eks_node_group.this.version
}

output "ami_release_version" {
  description = "The AMI release version or custom AMI ID reported by EKS."
  value       = aws_eks_node_group.this.release_version
}

output "upgrade_policy" {
  description = "The rolling upgrade policy of the node group."
  value = {
    strategy                   = aws_eks_node_group.this.update_config[0].update_strategy
    max_unavailable            = aws_eks_node_group.this.update_config[0].max_unavailable
    max_unavailable_percentage = aws_eks_node_group.this.update_config[0].max_unavailable_percentage
    force_upgrade              = aws_eks_node_group.this.force_update_version
  }
}

output "node_auto_repair_enabled" {
  description = "Whether EKS automatically repairs unhealthy nodes."
  value       = aws_eks_node_group.this.node_repair_config[0].enabled
}

output "node_labels" {
  description = "The Kubernetes labels managed through the EKS API."
  value       = aws_eks_node_group.this.labels
}

output "node_taints" {
  description = "The Kubernetes taints managed through the EKS API."
  value       = aws_eks_node_group.this.taint
}

output "asg_names" {
  description = "The names of the Auto Scaling groups managed by EKS."
  value       = flatten(aws_eks_node_group.this.resources[*].autoscaling_groups[*].name)
}

output "remote_access_security_group" {
  description = "The ID of the security group that EKS creates for remote access."
  value       = one(aws_eks_node_group.this.resources[*].remote_access_security_group_id)
}

output "resource_group" {
  description = "The resource group created to manage resources in this module."
  value = merge(
    {
      enabled = var.resource_group.enabled && var.module_tags_enabled
    },
    (var.resource_group.enabled && var.module_tags_enabled
      ? {
        arn  = module.resource_group[0].arn
        name = module.resource_group[0].name
      }
      : {}
    )
  )
}
