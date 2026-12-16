mock_provider "aws" {}

variables {
  name               = "test"
  vpc_id             = "vpc-12345678"
  subnet_ids         = ["subnet-aaaa", "subnet-bbbb"]
  instance_count     = 3
  ami_id             = "ami-12345678"
  allowed_http_cidrs = ["10.10.0.0/16"]
}

run "instances_are_hardened" {
  command = plan

  assert {
    condition     = length(aws_instance.web) == 3
    error_message = "Expected three instances"
  }

  assert {
    condition     = alltrue([for i in aws_instance.web : i.metadata_options[0].http_tokens == "required"])
    error_message = "IMDSv2 (http_tokens = required) must be enforced"
  }

  assert {
    condition     = alltrue([for i in aws_instance.web : i.root_block_device[0].encrypted])
    error_message = "Root volumes must be encrypted"
  }

  assert {
    condition     = alltrue([for i in aws_instance.web : i.associate_public_ip_address == false])
    error_message = "Instances must not get public IPs"
  }

  assert {
    condition     = aws_instance.web[2].subnet_id == "subnet-aaaa"
    error_message = "Instances should be spread round robin across subnets"
  }
}

run "no_ami_lookup_when_ami_is_given" {
  command = plan

  assert {
    condition     = length(data.aws_ami.al2023) == 0
    error_message = "The AMI data source should not run when ami_id is set"
  }
}

run "rejects_open_ingress" {
  command = plan

  variables {
    allowed_http_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.allowed_http_cidrs]
}

run "rejects_too_many_instances" {
  command = plan

  variables {
    instance_count = 50
  }

  expect_failures = [var.instance_count]
}
