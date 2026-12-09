mock_provider "aws" {
}

mock_provider "telemetry" {}

variables {
  name           = "arn-test"
  region         = "us-east-1"
  telemetry      = { enabled = false }
  resource_group = { enabled = false }
  cluster_name   = "example"
  principal      = "arn:aws:iam::123456789012:role/example"
}

run "no_policies" {
  command = plan
}

run "commercial_policy" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" }]
  }
}

run "govcloud_policy" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws-us-gov:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" }]
  }
}

run "china_policy" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws-cn:eks::aws:cluster-access-policy/AmazonEKSViewPolicy" }]
  }
}

run "malformed" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:eks:broken" }]
  }

  expect_failures = [var.kubernetes_permissions]
}

run "wrong_service" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:iam::aws:cluster-access-policy/example" }]
  }

  expect_failures = [var.kubernetes_permissions]
}

run "wrong_resource" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:eks::aws:cluster/example" }]
  }

  expect_failures = [var.kubernetes_permissions]
}

run "empty_policy" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:eks::aws:cluster-access-policy/" }]
  }

  expect_failures = [var.kubernetes_permissions]
}

run "customer_policy" {
  command = plan

  variables {
    kubernetes_permissions = [{ policy = "arn:aws:eks::123456789012:cluster-access-policy/example" }]
  }

  expect_failures = [var.kubernetes_permissions]
}
