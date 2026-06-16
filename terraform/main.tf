# Root Terraform Configuration orchestrating the Multi-Account Landing Zone

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# --- PROVIDERS ---

# 1. Management / Root Account Provider (Default)
provider "aws" {
  region = var.aws_region
}

# 2. Logging Account Provider
provider "aws" {
  alias  = "logging"
  region = var.aws_region
  assume_role {
    role_arn     = "arn:aws:iam::${module.organization.logging_account_id}:role/OrganizationAccountAccessRole"
    session_name = "LZ-Logging-Setup"
  }
}

# 3. Security Account Provider
provider "aws" {
  alias  = "security"
  region = var.aws_region
  assume_role {
    role_arn     = "arn:aws:iam::${module.organization.security_account_id}:role/OrganizationAccountAccessRole"
    session_name = "LZ-Security-Setup"
  }
}

# 4. Staging Account Provider
provider "aws" {
  alias  = "staging"
  region = var.aws_region
  assume_role {
    role_arn     = "arn:aws:iam::${module.organization.staging_account_id}:role/OrganizationAccountAccessRole"
    session_name = "LZ-Staging-Setup"
  }
}

# 5. Prod Account Provider
provider "aws" {
  alias  = "prod"
  region = var.aws_region
  assume_role {
    role_arn     = "arn:aws:iam::${module.organization.prod_account_id}:role/OrganizationAccountAccessRole"
    session_name = "LZ-Prod-Setup"
  }
}

# --- MODULES ---

# 1. Organization Module (OUs, Accounts, SCPs)
module "organization" {
  source = "./modules/organization"

  security_account_email = var.security_account_email
  logging_account_email  = var.logging_account_email
  staging_account_email  = var.staging_account_email
  prod_account_email     = var.prod_account_email
  allowed_regions        = var.allowed_regions
}

# 2. Centralized Logging Module (Deploys central S3 log bucket in logging account)
module "logging" {
  source = "./modules/logging"
  providers = {
    aws = aws.logging
  }

  log_bucket_name = var.log_bucket_name
}

# 3. Centralized Security Module (Configures GuardDuty, Security Hub, Access Analyzer)
module "security" {
  source = "./modules/security"
  providers = {
    aws.management = aws
    aws.security   = aws.security
  }

  security_account_id = module.organization.security_account_id
}

# 4. IAM Roles for Staging Account
module "iam_staging" {
  source = "./modules/iam"
  providers = {
    aws = aws.staging
  }

  management_account_id = module.organization.org_id # Root/Management Account Identifier
  security_account_id   = module.organization.security_account_id
  logging_account_id    = module.organization.logging_account_id
}

# 5. IAM Roles for Prod Account
module "iam_prod" {
  source = "./modules/iam"
  providers = {
    aws = aws.prod
  }

  management_account_id = module.organization.org_id
  security_account_id   = module.organization.security_account_id
  logging_account_id    = module.organization.logging_account_id
}
