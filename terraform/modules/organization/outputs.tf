output "org_id" {
  description = "The ID of the AWS Organization"
  value       = aws_organizations_organization.org.id
}

output "security_account_id" {
  description = "The Account ID of the Security account"
  value       = aws_organizations_account.security.id
}

output "logging_account_id" {
  description = "The Account ID of the Logging account"
  value       = aws_organizations_account.logging.id
}

output "staging_account_id" {
  description = "The Account ID of the Staging account"
  value       = aws_organizations_account.staging.id
}

output "prod_account_id" {
  description = "The Account ID of the Prod account"
  value       = aws_organizations_account.prod.id
}
