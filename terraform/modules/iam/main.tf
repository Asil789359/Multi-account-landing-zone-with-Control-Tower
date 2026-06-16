# Cross-Account IAM Roles (to be deployed in Member Accounts: Prod, Staging, etc.)

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

# --- 1. Security Audit Role ---
# Allows the Security account to perform security audits and read resource configurations
resource "aws_iam_role" "security_audit" {
  name        = "SecurityAuditCrossAccountRole"
  description = "Role assumed by the Security account to perform security checks"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.security_account_id}:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "security_audit_attach" {
  role       = aws_iam_role.security_audit.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}


# --- 2. Log Reader Role ---
# Allows the Logging account to read log configurations, flow logs, etc. if needed
resource "aws_iam_role" "log_reader" {
  name        = "LogReaderCrossAccountRole"
  description = "Role assumed by the Logging account to read log settings and configs"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.logging_account_id}:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "log_reader_attach" {
  role       = aws_iam_role.log_reader.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}


# --- 3. Cross Account Admin Role ---
# Allows administrators from the Management (Root) account to perform operations
resource "aws_iam_role" "cross_account_admin" {
  name        = "OrganizationAccountAccessRole"
  description = "Role assumed by Management account administrators to manage this account"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.management_account_id}:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cross_account_admin_attach" {
  role       = aws_iam_role.cross_account_admin.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
