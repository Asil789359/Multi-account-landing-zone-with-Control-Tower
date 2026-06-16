output "security_detector_id" {
  description = "The GuardDuty Detector ID in the Security account"
  value       = aws_guardduty_detector.security_gd.id
}

output "analyzer_arn" {
  description = "The ARN of the central IAM Access Analyzer"
  value       = aws_accessanalyzer_analyzer.central_analyzer.arn
}
