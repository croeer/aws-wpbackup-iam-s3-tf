variable "wordpress_instance_name" {
  description = "Name of the homepage/website (used in bucket and resource naming)"
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.wordpress_instance_name))
    error_message = "wordpress_instance_name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "account_id" {
  description = "AWS account ID (used in bucket naming)"
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit number."
  }
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod) - used for tagging and resource naming. Can be passed from Terragrunt locals."
  type        = string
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
