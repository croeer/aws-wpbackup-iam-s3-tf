variable "bucket_name" {
  description = "Name of the S3 bucket for backups (must be globally unique)"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9.-]+$", var.bucket_name))
    error_message = "bucket_name must be a valid S3 bucket name (lowercase letters, numbers, dots, and hyphens)."
  }
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod) - used for tagging and resource naming"
  type        = string
  default     = "prod"
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "enable_versioning" {
  description = "Enable versioning on the S3 bucket"
  type        = bool
  default     = true
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}
