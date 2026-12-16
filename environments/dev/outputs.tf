output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnets the web servers run in"
  value       = module.network.private_subnet_ids
}

output "web_instance_ids" {
  description = "Web server instance IDs"
  value       = module.web.instance_ids
}

output "artifacts_bucket" {
  description = "Artifacts bucket name"
  value       = module.artifacts.bucket_id
}
