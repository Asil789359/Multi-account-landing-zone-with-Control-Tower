# Centralized Security Configuration (GuardDuty, Security Hub, IAM Access Analyzer)

terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.management, aws.security]
    }
  }
}

# --- 1. DELEGATED ADMINISTRATORS (Configured in Management Account) ---

# Delegate GuardDuty administration to Security Account
resource "aws_guardduty_organization_admin_account" "gd_admin" {
  provider         = aws.management
  admin_account_id = var.security_account_id
}

# Delegate Security Hub administration to Security Account
resource "aws_securityhub_organization_admin_account" "sh_admin" {
  provider         = aws.management
  admin_account_id = var.security_account_id
}

# Delegate IAM Access Analyzer to Security Account
resource "aws_organizations_delegated_administrator" "analyzer_admin" {
  provider          = aws.management
  account_id        = var.security_account_id
  service_principal = "access-analyzer.amazonaws.com"
}


# --- 2. SECURITY SERVICES ENABLEMENT (Configured in Security Account) ---

# Enable GuardDuty Detector in the Security Account
resource "aws_guardduty_detector" "security_gd" {
  provider = aws.security
  enable   = true
}

# Auto-enable GuardDuty for new organization accounts and enable for existing ones
resource "aws_guardduty_organization_configuration" "gd_config" {
  provider    = aws.security
  detector_id = aws_guardduty_detector.security_gd.id
  auto_enable = true

  # Ensure delegation is complete before enabling configuration
  depends_on = [aws_guardduty_organization_admin_account.gd_admin]
}

# Enable Security Hub in the Security Account
resource "aws_securityhub_account" "security_sh" {
  provider = aws.security
}

# Auto-enable Security Hub for new organization accounts
resource "aws_securityhub_organization_configuration" "sh_config" {
  provider    = aws.security
  auto_enable = true

  depends_on = [aws_securityhub_organization_admin_account.sh_admin]
}

# Enable central Access Analyzer in the Security Account
resource "aws_accessanalyzer_analyzer" "central_analyzer" {
  provider      = aws.security
  analyzer_name = "central-organization-analyzer"
  type          = "ORGANIZATION"
}
