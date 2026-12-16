# Settings of the prod environment are the defaults below; override with -var or TF_VAR_*.

variable "project" {
  description = "Project name, used in resource names and tags"
  type        = string
  default     = "awslab"
}

variable "environment" {
  description = "Environment name (dev, prod, ...)"
  type        = string
  default     = "prod"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.20.0.0/16"
}

variable "azs" {
  description = "Availability zones to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "instance_count" {
  description = "Number of web servers"
  type        = number
  default     = 3
}

variable "instance_type" {
  description = "EC2 instance type for the web servers"
  type        = string
  default     = "t3.small"
}

variable "ami_id" {
  description = "AMI for the web servers; null looks up Amazon Linux 2023"
  type        = string
  default     = null
}

variable "bucket_suffix" {
  description = "Suffix that makes the artifacts bucket name globally unique"
  type        = string
  default     = "konsbour-lab"
}

variable "use_localstack" {
  description = "Send all AWS calls to LocalStack instead of real AWS"
  type        = bool
  default     = false
}

variable "localstack_endpoint" {
  description = "LocalStack endpoint used when use_localstack is true"
  type        = string
  default     = "http://localhost:4566"
}
