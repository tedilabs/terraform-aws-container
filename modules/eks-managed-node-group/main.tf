locals {
  metadata = {
    package = "terraform-aws-container"
    version = trimspace(file("${path.module}/../../VERSION"))
    module  = basename(path.module)
    name    = "${var.cluster_name}/${var.name}"
  }
  module_tags = var.module_tags_enabled ? {
    "module.terraform.io/package"   = local.metadata.package
    "module.terraform.io/version"   = local.metadata.version
    "module.terraform.io/name"      = local.metadata.module
    "module.terraform.io/full-name" = "${local.metadata.package}/${local.metadata.module}"
    "module.terraform.io/instance"  = local.metadata.name
  } : {}
}


###################################################
# EKS Managed Node Group
###################################################

resource "aws_eks_node_group" "this" {
  region = var.region

  cluster_name    = var.cluster_name
  node_group_name = var.name
  node_role_arn   = var.node_role
  subnet_ids      = var.subnets

  capacity_type  = var.capacity_type
  instance_types = var.instance_types
  ami_type       = var.ami_type
  disk_size      = var.root_volume_size

  scaling_config {
    min_size     = var.min_size
    max_size     = var.max_size
    desired_size = coalesce(var.desired_size, var.min_size)
  }

  dynamic "launch_template" {
    for_each = var.launch_template != null ? [var.launch_template] : []

    content {
      id      = launch_template.value.id
      name    = launch_template.value.name
      version = launch_template.value.version
    }
  }

  dynamic "remote_access" {
    for_each = var.remote_access != null ? [var.remote_access] : []

    content {
      ec2_ssh_key               = remote_access.value.ssh_key
      source_security_group_ids = remote_access.value.source_security_groups
    }
  }


  ## Versioning
  version              = var.kubernetes_version
  release_version      = var.ami_release_version
  force_update_version = var.upgrade_policy.force_upgrade

  update_config {
    update_strategy = var.upgrade_policy.strategy
    max_unavailable = (var.upgrade_policy.max_unavailable_percentage == null
      ? coalesce(var.upgrade_policy.max_unavailable, 1)
      : null
    )
    max_unavailable_percentage = var.upgrade_policy.max_unavailable_percentage
  }

  node_repair_config {
    enabled = var.node_auto_repair_enabled
  }


  ## Kubernetes
  labels = var.node_labels

  dynamic "taint" {
    for_each = var.node_taints

    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }

  tags = merge(
    {
      "Name" = var.name
    },
    local.module_tags,
    var.tags,
  )

  lifecycle {
    # Let Cluster Autoscaler manage the desired size after creation.
    ignore_changes = [scaling_config[0].desired_size]

    postcondition {
      condition = (
        self.scaling_config[0].desired_size >= var.min_size &&
        self.scaling_config[0].desired_size <= var.max_size
      )
      error_message = "The current desired size is outside the new scaling bounds. Scale the node group into the new range before tightening the bounds."
    }
  }
}
