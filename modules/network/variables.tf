variable "name" {
  description = "Name prefix for every network resource"
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR, for example 10.10.0.0/16"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.cidr_block)) && tonumber(split("/", var.cidr_block)[1]) <= 20
    error_message = "cidr_block must be a valid IPv4 CIDR of /20 or larger."
  }
}

variable "azs" {
  description = "Availability zones; one public and one private subnet is created in each"
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 1 && length(var.azs) <= 6
    error_message = "Use between 1 and 6 availability zones."
  }
}

variable "enable_flow_logs" {
  description = "Send VPC flow logs to CloudWatch Logs"
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "Retention of the flow log group"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags for every resource"
  type        = map(string)
  default     = {}
}
