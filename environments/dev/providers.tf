locals {
  # With use_localstack = true every AWS API call goes to LocalStack on localhost
  localstack = var.use_localstack ? var.localstack_endpoint : null
}

provider "aws" {
  region = var.region

  # Real AWS: credentials come from the environment (AWS_PROFILE, SSO, CI OIDC role...)
  access_key                  = var.use_localstack ? "test" : null
  secret_key                  = var.use_localstack ? "test" : null
  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  skip_requesting_account_id  = var.use_localstack
  s3_use_path_style           = var.use_localstack

  endpoints {
    ec2        = local.localstack
    iam        = local.localstack
    kms        = local.localstack
    logs       = local.localstack
    s3         = local.localstack
    sts        = local.localstack
    cloudwatch = local.localstack
  }

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
