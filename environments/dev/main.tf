locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name       = local.name
  cidr_block = var.vpc_cidr
  azs        = var.azs

  # LocalStack (community edition) does not handle flow logs, detailed monitoring or
  # EC2 instance creation with this provider version, so on LocalStack these are off;
  # the module unit tests cover them and they are all on against real AWS
  enable_flow_logs = !var.use_localstack
}

module "artifacts" {
  source = "../../modules/s3_bucket"

  bucket_name   = "${local.name}-artifacts-${var.bucket_suffix}"
  force_destroy = var.environment != "prod"
}

module "web" {
  source = "../../modules/web_server"

  name           = local.name
  vpc_id         = module.network.vpc_id
  subnet_ids     = module.network.private_subnet_ids
  instance_count = var.use_localstack ? 0 : var.instance_count
  instance_type  = var.instance_type
  ami_id         = var.ami_id

  detailed_monitoring = !var.use_localstack # see the network module comment above
  # Only traffic from inside the VPC (for example a future load balancer)
  allowed_http_cidrs = [module.network.vpc_cidr]
}
