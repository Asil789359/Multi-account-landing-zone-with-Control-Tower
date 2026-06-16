variable "security_account_id" {
  type        = string
  description = "The AWS Account ID of the Security Account"
}

variable "logging_account_id" {
  type        = string
  description = "The AWS Account ID of the Logging Account"
}

variable "management_account_id" {
  type        = string
  description = "The AWS Account ID of the Management (Root) Account"
}
