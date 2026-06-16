# AWS Multi-Account Landing Zone with Control Tower Design

This repository contains the Infrastructure as Code (IaC) configuration using Terraform to build and govern a multi-account AWS environment. It establishes a secure foundations zone with strict boundaries, central logging, and central threat analysis.

---

## 🏗️ Architecture Design

```mermaid
graph TD
    Root[AWS Organizations Root] --> CoreOU[Core / Security OU]
    Root --> WorkloadsOU[Workloads OU]
    
    CoreOU --> SecurityAcc[Security Account]
    CoreOU --> LoggingAcc[Logging Account]
    
    WorkloadsOU --> ProdAcc[Prod Account]
    WorkloadsOU --> StagingAcc[Staging Account]

    subgraph "Logging Account"
        S3[Centralized S3 Log Bucket]
        KMS[KMS Key for Log Encryption]
    end

    subgraph "Security Account"
        GD_Admin[GuardDuty Delegated Admin]
        SH_Admin[Security Hub Delegated Admin]
    end

    subgraph "All Accounts"
        CT[CloudTrail Logs] --> S3
        GD_Member[GuardDuty Member] --> GD_Admin
        SH_Member[Security Hub Member] --> SH_Admin
    end
```

### Account Boundaries & Responsibilities

1. **Management (Root) Account**: Holds the AWS Organization and billing configuration. It delegates operational control of security services to the Security account and does not contain workload resources.
2. **Security Account**: Serves as the centralized operations center for security alerts. It acts as the Delegated Administrator for:
   - **AWS GuardDuty**: Centralized threat monitoring across all accounts.
   - **AWS Security Hub**: Centralized posture management and compliance checks.
   - **IAM Access Analyzer**: Identifies resources shared outside trust boundaries.
3. **Logging Account**: Acts as an immutable storage vault for auditing. It hosts a centralized S3 bucket where CloudTrail and VPC Flow Logs are delivered from all organization accounts. Access is strictly locked down.
4. **Staging / Prod Accounts**: Environment-isolated workload boundaries. No communication is allowed between them unless explicitly routed, ensuring security and failure-domain boundaries.

---

## 🔒 Governance & Service Control Policies (SCPs)

Service Control Policies are attached at the Organization root and OU level to enforce guardrails:
* **Prevent Organization Exit**: Denies child accounts the ability to leave the organization.
* **Protect Logging Infrastructure**: Prevents disabling CloudTrail or deleting the central logging configuration.
* **Geofencing / Region Lock**: Denies API calls in regions outside of the approved list (e.g., only allowing `us-east-1` and `us-west-2`), minimizing the attack surface.

---

## 🛠️ Getting Started & Setup Guide

### Prerequisites
1. Installed **Terraform** (>= 1.3.0).
2. Four unique email addresses to create the child accounts.
3. AWS Credentials configured for the **Management Account**.

### Deployment Steps

1. **Clone & Configure**:
   Copy the example variables file:
   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   ```
   Fill in the unique email addresses and choose a globally unique S3 bucket name.

2. **Initialize Terraform**:
   ```bash
   cd terraform
   terraform init
   ```

3. **Verify Design Plan**:
   ```bash
   terraform plan
   ```

4. **Deploy the Landing Zone**:
   ```bash
   terraform apply
   ```

> [!IMPORTANT]
> Since child accounts are created asynchronously, it may take a few minutes for the AWS Organizations service to make the new accounts active and ready for STS AssumeRole. If you encounter credential errors during the initial run, wait 2–3 minutes and run `terraform apply` again.

---

## 🚀 Future Roadmap & Control Tower Integration
While this project sets up the organization structures natively via Terraform, you can seamlessly integrate it with **AWS Control Tower** by:
* Importing the OUs and existing accounts into AWS Control Tower.
* Enabling **Account Factory for Terraform (AFT)** to automate account provisioning via GitOps pipelines.
