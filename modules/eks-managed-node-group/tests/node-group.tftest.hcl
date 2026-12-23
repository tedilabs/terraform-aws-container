mock_provider "aws" {}
mock_provider "telemetry" {}

variables {
  name           = "workers"
  region         = "us-east-1"
  telemetry      = { enabled = false }
  resource_group = { enabled = false }
  cluster_name   = "example"
  node_role      = "arn:aws:iam::123456789012:role/example-node"
  subnets        = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  min_size       = 1
  max_size       = 4
  tags           = { Name = "custom-name" }
}

run "defaults" {
  command = apply

  override_resource {
    target = aws_eks_node_group.this
    values = {
      resources = [{
        autoscaling_groups = [{ name = "eks-workers" }]
      }]
    }
  }

  assert {
    condition = (
      output.desired_size == var.min_size &&
      output.capacity_type == "ON_DEMAND" &&
      output.upgrade_policy.max_unavailable == 1 &&
      one(output.asg_names) == "eks-workers"
    )
    error_message = "The group must start at the minimum size with On-Demand nodes, update one node at a time and expose the backing Auto Scaling group."
  }

  assert {
    condition = (
      aws_eks_node_group.this.tags["module.terraform.io/instance"] == "example/workers" &&
      aws_eks_node_group.this.tags["Name"] == "custom-name"
    )
    error_message = "The node group must preserve module tags and allow the caller to override the Name tag."
  }
}

run "preserve_desired_size" {
  command = plan

  variables {
    desired_size = 3
    max_size     = 5
  }

  assert {
    condition     = output.desired_size == run.defaults.desired_size && output.max_size == 5
    error_message = "After creation Terraform must update the scaling bounds without resetting the desired size."
  }
}

run "minimum_above_current_desired_size" {
  command = plan

  variables {
    min_size     = 2
    desired_size = 2
  }

  expect_failures = [aws_eks_node_group.this]
}

run "spot_with_launch_template" {
  command   = plan
  state_key = "spot"

  variables {
    min_size                 = 0
    desired_size             = 2
    capacity_type            = "SPOT"
    instance_types           = ["m5.large", "m6i.large"]
    launch_template          = { id = "lt-0123456789abcdef0", version = 3 }
    node_labels              = { workload = "batch" }
    node_taints              = [{ key = "batch", effect = "NO_SCHEDULE" }]
    upgrade_policy           = { strategy = "MINIMAL", max_unavailable_percentage = 25, force_upgrade = true }
    node_auto_repair_enabled = true
  }

  assert {
    condition = (
      aws_eks_node_group.this.scaling_config[0].desired_size == 2 &&
      aws_eks_node_group.this.capacity_type == "SPOT" &&
      aws_eks_node_group.this.instance_types == var.instance_types &&
      aws_eks_node_group.this.launch_template[0].id == var.launch_template.id &&
      aws_eks_node_group.this.launch_template[0].version == "3"
    )
    error_message = "The Spot group must start with the requested node count, instance types and launch template version."
  }

  assert {
    condition = (
      aws_eks_node_group.this.labels["workload"] == "batch" &&
      one(aws_eks_node_group.this.taint).key == "batch" &&
      one(aws_eks_node_group.this.taint).effect == "NO_SCHEDULE"
    )
    error_message = "The node group must apply the Kubernetes labels and taints."
  }

  assert {
    condition = (
      aws_eks_node_group.this.update_config[0].update_strategy == "MINIMAL" &&
      aws_eks_node_group.this.update_config[0].max_unavailable_percentage == 25 &&
      aws_eks_node_group.this.force_update_version &&
      aws_eks_node_group.this.node_repair_config[0].enabled
    )
    error_message = "The node group must apply the upgrade and repair settings."
  }
}

run "restricted_remote_access" {
  command   = plan
  state_key = "remote"

  variables {
    remote_access    = { ssh_key = "example", source_security_groups = ["sg-0123456789abcdef0"] }
    root_volume_size = 40
    resource_group   = {}
  }

  assert {
    condition = (
      aws_eks_node_group.this.remote_access[0].ec2_ssh_key == "example" &&
      one(aws_eks_node_group.this.remote_access[0].source_security_group_ids) == "sg-0123456789abcdef0" &&
      output.root_volume_size == 40
    )
    error_message = "The group must use the specified key, source security group and disk size."
  }

  assert {
    condition     = endswith(output.resource_group.name, ".example-workers")
    error_message = "The generated resource group name must include the cluster and node group names."
  }
}

run "capacity_block_without_launch_template" {
  command = plan

  variables { capacity_type = "CAPACITY_BLOCK" }

  expect_failures = [var.capacity_type]
}

run "maximum_below_minimum" {
  command = plan

  variables { min_size = 5 }

  expect_failures = [var.max_size]
}

run "desired_size_out_of_range" {
  command = plan

  variables { desired_size = 5 }

  expect_failures = [var.desired_size]
}

run "launch_template_id_and_name" {
  command = plan

  variables {
    launch_template = { id = "lt-0123456789abcdef0", name = "example", version = 1 }
  }

  expect_failures = [var.launch_template]
}

run "root_volume_size_with_launch_template" {
  command = plan

  variables {
    launch_template  = { name = "example", version = 1 }
    root_volume_size = 40
  }

  expect_failures = [var.root_volume_size]
}

run "unrestricted_remote_access" {
  command = plan

  variables {
    remote_access = { ssh_key = "example", source_security_groups = [] }
  }

  expect_failures = [var.remote_access]
}

run "remote_access_with_launch_template" {
  command = plan

  variables {
    launch_template = { name = "example", version = 1 }
    remote_access   = { ssh_key = "example", source_security_groups = ["sg-0123456789abcdef0"] }
  }

  expect_failures = [var.remote_access]
}

run "conflicting_upgrade_limits" {
  command = plan

  variables {
    upgrade_policy = { max_unavailable = 1, max_unavailable_percentage = 25 }
  }

  expect_failures = [var.upgrade_policy]
}

run "invalid_taint_effect" {
  command = plan

  variables {
    node_taints = [{ key = "batch", effect = "INVALID" }]
  }

  expect_failures = [var.node_taints]
}
