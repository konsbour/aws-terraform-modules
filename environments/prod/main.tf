locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name       = local.name
  cidr_block = var.vpc_cidr
  azs        = var.azs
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
  instance_count = var.instance_count
  instance_type  = var.instance_type
  ami_id         = var.ami_id
  # Only traffic from inside the VPC (for example a future load balancer)
  allowed_http_cidrs = [module.network.vpc_cidr]
}
