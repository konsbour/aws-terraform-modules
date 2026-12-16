variable "bucket_name" {
  description = "Globally unique bucket name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3-63 characters: lowercase letters, digits, '.' and '-'."
  }
}

variable "noncurrent_version_days" {
  description = "Delete old object versions after this many days"
  type        = number
  default     = 30
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete a bucket that still has objects (labs only)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags for every resource"
  type        = map(string)
  default     = {}
}
