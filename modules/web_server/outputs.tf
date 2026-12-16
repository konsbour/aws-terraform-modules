output "instance_ids" {
  description = "IDs of the web server instances"
  value       = aws_instance.web[*].id
}

output "private_ips" {
  description = "Private IPs of the web server instances"
  value       = aws_instance.web[*].private_ip
}

output "security_group_id" {
  description = "Security group of the web servers"
  value       = aws_security_group.web.id
}
