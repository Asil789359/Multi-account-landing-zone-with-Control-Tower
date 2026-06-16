output "security_audit_role_arn" {
  description = "The ARN of the SecurityAuditCrossAccountRole"
  value       = aws_iam_role.security_audit.arn
}

output "log_reader_role_arn" {
  description = "The ARN of the LogReaderCrossAccountRole"
  value       = aws_iam_role.log_reader.arn
}

output "cross_account_admin_role_arn" {
  description = "The ARN of the OrganizationAccountAccessRole"
  value       = aws_iam_role.cross_account_admin.arn
}
