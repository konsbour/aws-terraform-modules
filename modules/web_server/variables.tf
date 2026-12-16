variable "name" {
  description = "Name prefix for the instances and their security group"
  type        = string
}

variable "vpc_id" {
  description = "VPC to place the security group in"
  type        = string
}

variable "subnet_ids" {
  description = "Subnets to spread the instances across (round robin)"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) > 0
    error_message = "At least one subnet is required."
  }
}

variable "instance_count" {
  description = "Number of web servers"
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10
    error_message = "instance_count must be between 1 and 10."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "AMI to use; null looks up the latest Amazon Linux 2023"
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Root volume size in GiB"
  type        = number
  default     = 10
}

variable "allowed_http_cidrs" {
  description = "CIDRs allowed to reach ports 80 and 443 (for example the VPC or a load balancer subnet)"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_http_cidrs : can(cidrhost(c, 0)) && c != "0.0.0.0/0"])
    error_message = "allowed_http_cidrs must be valid CIDRs and must not be 0.0.0.0/0."
  }
}

variable "detailed_monitoring" {
  description = "1-minute CloudWatch metrics for the instances (costs extra on real AWS)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags for every resource"
  type        = map(string)
  default     = {}
}
