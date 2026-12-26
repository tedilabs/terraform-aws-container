mock_provider "aws" {}
mock_provider "telemetry" {}

variables {
  name           = "aws-ebs-csi-driver"
  region         = "us-east-1"
  telemetry      = { enabled = false }
  resource_group = { enabled = false }
  cluster_name   = "example"
}

run "default_namespace" {
  command = plan

  assert {
    condition     = length(aws_eks_addon.this.namespace_config) == 0
    error_message = "Omitting the namespace must leave the choice of namespace to EKS."
  }
}

run "custom_namespace" {
  command = plan

  variables {
    namespace = "storage-system"
  }

  assert {
    condition = (
      one(aws_eks_addon.this.namespace_config).namespace == var.namespace &&
      output.namespace == var.namespace
    )
    error_message = "The add-on must use and expose the requested namespace."
  }
}
