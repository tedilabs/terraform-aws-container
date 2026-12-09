mock_provider "aws" {
  mock_data "aws_subnet" {
    defaults = {
      vpc_id            = "vpc-0123456789abcdef0"
      availability_zone = "us-east-1a"
    }
  }
}

variables {
  name             = "example"
  region           = "us-east-1"
  telemetry        = { enabled = false }
  resource_group   = { enabled = false }
  cluster_name     = "example"
  instance_ami     = "ami-0123456789abcdef0"
  instance_profile = "example"
  instance_ssh_key = "example"
  instance_type    = "m5.large"
  max_size         = 2
  min_size         = 1
  subnet_ids       = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
}

run "all_protocols_without_ports" {
  command = plan

  variables {
    default_security_group = { ingress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"] }], egress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"] }] }
  }

  assert {
    condition = (
      module.security_group[0].ingress_rules["test/ipv4/0"].protocol == "-1" &&
      module.security_group[0].ingress_rules["test/ipv4/0"].from_port == null &&
      module.security_group[0].ingress_rules["test/ipv4/0"].to_port == null
    )
    error_message = "The ingress rule must preserve protocol-specific port semantics in the AWS resource."
  }

  assert {
    condition = (
      module.security_group[0].egress_rules["test/ipv4/0"].protocol == "-1" &&
      module.security_group[0].egress_rules["test/ipv4/0"].from_port == null &&
      module.security_group[0].egress_rules["test/ipv4/0"].to_port == null
    )
    error_message = "The egress rule must preserve protocol-specific port semantics in the AWS resource."
  }
}

run "legacy_all_protocol_ports" {
  command = plan

  variables {
    default_security_group = { ingress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"], from_port = 1, to_port = 65535 }], egress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"], from_port = 1, to_port = 65535 }] }
  }

  assert {
    condition = (
      module.security_group[0].ingress_rules["test/ipv4/0"].protocol == "-1" &&
      module.security_group[0].ingress_rules["test/ipv4/0"].from_port == null &&
      module.security_group[0].ingress_rules["test/ipv4/0"].to_port == null
    )
    error_message = "The ingress rule must preserve protocol-specific port semantics in the AWS resource."
  }

  assert {
    condition = (
      module.security_group[0].egress_rules["test/ipv4/0"].protocol == "-1" &&
      module.security_group[0].egress_rules["test/ipv4/0"].from_port == null &&
      module.security_group[0].egress_rules["test/ipv4/0"].to_port == null
    )
    error_message = "The egress rule must preserve protocol-specific port semantics in the AWS resource."
  }
}

run "tcp_udp_ports" {
  command = plan

  variables {
    default_security_group = { ingress_rules = [{ id = "test", protocol = "tcp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 443, to_port = 443 }], egress_rules = [{ id = "test", protocol = "udp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 53, to_port = 53 }] }
  }

  assert {
    condition = (
      module.security_group[0].ingress_rules["test/ipv4/0"].protocol == "tcp" &&
      module.security_group[0].ingress_rules["test/ipv4/0"].from_port == 443 &&
      module.security_group[0].ingress_rules["test/ipv4/0"].to_port == 443
    )
    error_message = "The ingress rule must preserve protocol-specific port semantics in the AWS resource."
  }

  assert {
    condition = (
      module.security_group[0].egress_rules["test/ipv4/0"].protocol == "udp" &&
      module.security_group[0].egress_rules["test/ipv4/0"].from_port == 53 &&
      module.security_group[0].egress_rules["test/ipv4/0"].to_port == 53
    )
    error_message = "The egress rule must preserve protocol-specific port semantics in the AWS resource."
  }
}

run "icmp_type_and_code" {
  command = plan

  variables {
    default_security_group = { ingress_rules = [{ id = "test", protocol = "icmp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 8, to_port = -1 }], egress_rules = [{ id = "test", protocol = "icmpv6", ipv4_cidrs = ["10.0.0.0/8"], from_port = 128, to_port = 0 }] }
  }

  assert {
    condition = (
      module.security_group[0].ingress_rules["test/ipv4/0"].protocol == "icmp" &&
      module.security_group[0].ingress_rules["test/ipv4/0"].from_port == 8 &&
      module.security_group[0].ingress_rules["test/ipv4/0"].to_port == -1
    )
    error_message = "The ingress rule must preserve protocol-specific port semantics in the AWS resource."
  }

  assert {
    condition = (
      module.security_group[0].egress_rules["test/ipv4/0"].protocol == "icmpv6" &&
      module.security_group[0].egress_rules["test/ipv4/0"].from_port == 128 &&
      module.security_group[0].egress_rules["test/ipv4/0"].to_port == 0
    )
    error_message = "The egress rule must preserve protocol-specific port semantics in the AWS resource."
  }
}
