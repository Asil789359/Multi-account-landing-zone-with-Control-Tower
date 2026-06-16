variable "aws_region" {
  type        = string
  description = "Primary AWS region for deployment"
  default     = "us-east-1"
}

variable "allowed_regions" {
  type        = list(string)
  description = "List of regions allowed by SCP"
  default     = ["us-east-1", "us-west-2"]
}

variable "security_account_email" {
  type        = string
  description = "Unique email address for the Security account"
}

variable "logging_account_email" {
  type        = string
  description = "Unique email address for the Logging account"
}

variable "staging_account_email" {
  type        = string
  description = "Unique email address for the Staging account"
}

variable "prod_account_email" {
  type        = string
  description = "Unique email address for the Prod account"
}

variable "log_bucket_name" {
  type        = string
  description = "Globally unique name for the centralized S3 bucket for audit logs"
}
