terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # State: local file for the lab. For a team, store it remotely with locking, e.g.
  # backend "s3" {
  #   bucket       = "my-terraform-state"
  #   key          = "aws-terraform-modules/prod/terraform.tfstate"
  #   region       = "eu-central-1"
  #   use_lockfile = true
  #   encrypt      = true
  # }
}
