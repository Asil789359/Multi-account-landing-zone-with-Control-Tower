output "organization_id" {
  description = "AWS Organization ID"
  value       = module.organization.org_id
}

output "account_ids" {
  description = "Map of created AWS Accounts and their corresponding IDs"
  value = {
    security = module.organization.security_account_id
    logging  = module.organization.logging_account_id
    staging  = module.organization.staging_account_id
    prod     = module.organization.prod_account_id
  }
}

output "log_bucket_name" {
  description = "Name of the centralized audit log bucket"
  value       = module.logging.log_bucket_id
}

output "central_security_analyzer_arn" {
  description = "ARN of the central IAM Access Analyzer"
  value       = module.security.analyzer_arn
}
