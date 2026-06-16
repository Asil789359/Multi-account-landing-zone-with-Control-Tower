# AWS Organizations OUs, Accounts, and SCP Attachments

# Root organization
resource "aws_organizations_organization" "org" {
  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "securityhub.amazonaws.com",
    "access-analyzer.amazonaws.com"
  ]

  enabled_policy_types = [
    "SERVICE_CONTROL_POLICY"
  ]
}

# Organizational Units
resource "aws_organizations_organizational_unit" "core" {
  name      = "Core"
  parent_id = aws_organizations_organization.org.roots[0].id
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = aws_organizations_organization.org.roots[0].id
}

# Core Accounts
resource "aws_organizations_account" "security" {
  name      = "security"
  email     = var.security_account_email
  parent_id = aws_organizations_organizational_unit.core.id

  # Allow IAM user access to billing if needed
  iam_user_access_to_billing = "ALLOW"

  lifecycle {
    ignore_changes = [role_name]
  }
}

resource "aws_organizations_account" "logging" {
  name      = "logging"
  email     = var.logging_account_email
  parent_id = aws_organizations_organizational_unit.core.id

  iam_user_access_to_billing = "ALLOW"

  lifecycle {
    ignore_changes = [role_name]
  }
}

# Workloads Accounts
resource "aws_organizations_account" "staging" {
  name      = "staging"
  email     = var.staging_account_email
  parent_id = aws_organizations_organizational_unit.workloads.id

  iam_user_access_to_billing = "ALLOW"

  lifecycle {
    ignore_changes = [role_name]
  }
}

resource "aws_organizations_account" "prod" {
  name      = "prod"
  email     = var.prod_account_email
  parent_id = aws_organizations_organizational_unit.workloads.id

  iam_user_access_to_billing = "ALLOW"

  lifecycle {
    ignore_changes = [role_name]
  }
}

# SCP Attachments
resource "aws_organizations_policy_attachment" "prevent_leave_root" {
  policy_id = aws_organizations_policy.prevent_leave_org.id
  target_id = aws_organizations_organization.org.roots[0].id
}

resource "aws_organizations_policy_attachment" "protect_cloudtrail_workloads" {
  policy_id = aws_organizations_policy.protect_cloudtrail.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "region_lock_workloads" {
  policy_id = aws_organizations_policy.region_lock.id
  target_id = aws_organizations_organizational_unit.workloads.id
}
