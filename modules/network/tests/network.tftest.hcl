mock_provider "aws" {}

variables {
  name       = "test"
  cidr_block = "10.10.0.0/16"
  azs        = ["eu-central-1a", "eu-central-1b"]
}

run "one_public_and_one_private_subnet_per_az" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Expected two public and two private subnets"
  }

  assert {
    condition     = aws_subnet.public[0].cidr_block == "10.10.0.0/24" && aws_subnet.private[1].cidr_block == "10.10.101.0/24"
    error_message = "Subnet CIDRs are not carved as expected"
  }

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.map_public_ip_on_launch == false])
    error_message = "Public subnets must not auto-assign public IPs"
  }
}

run "flow_logs_can_be_disabled" {
  command = plan

  variables {
    enable_flow_logs = false
  }

  assert {
    condition     = length(aws_flow_log.this) == 0 && length(aws_cloudwatch_log_group.flow) == 0
    error_message = "No flow log resources expected when disabled"
  }
}

run "rejects_invalid_cidr" {
  command = plan

  variables {
    cidr_block = "10.10.0.0/28"
  }

  expect_failures = [var.cidr_block]
}

run "rejects_empty_az_list" {
  command = plan

  variables {
    azs = []
  }

  expect_failures = [var.azs]
}
