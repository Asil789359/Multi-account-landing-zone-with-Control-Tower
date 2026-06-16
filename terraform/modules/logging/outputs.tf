output "log_bucket_arn" {
  description = "The ARN of the centralized S3 log bucket"
  value       = aws_s3_bucket.audit_logs.arn
}

output "log_bucket_id" {
  description = "The Name/ID of the centralized S3 log bucket"
  value       = aws_s3_bucket.audit_logs.id
}

output "log_key_arn" {
  description = "The ARN of the KMS key used for log encryption"
  value       = aws_kms_key.log_key.arn
}
