# AWS Security Monitoring and Alerting Automation Using Terraform

## Project Overview

This project provisions AWS infrastructure using Terraform and demonstrates infrastructure monitoring, audit logging, threat detection, and email alerting.

The solution uses AWS native services to monitor an EC2 instance, record AWS management activity, detect potential threats, and send notifications.

## Architecture

```text
                         AWS Environment
                               |
                           Amazon VPC
                               |
                         Public Subnet
                               |
                        Internet Gateway
                               |
                         Security Group
                               |
                          EC2 Instance
                         Ubuntu 24.04
                               |
                      IAM Instance Profile
                               |
                      AWS Systems Manager

       EC2 CPU Monitoring                 AWS Security Monitoring
               |                                    |
          CloudWatch                            GuardDuty
               |                                    |
               |                                EventBridge
               |                                    |
               +----------------+-------------------+
                                |
                            Amazon SNS
                                |
                         Email Notifications

       AWS CloudTrail --------------------> Amazon S3
       (Management event audit logs)       (Log storage)
```

## AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Isolated network for project resources |
| Amazon EC2 | Ubuntu 24.04 monitoring instance |
| IAM | Roles and permissions |
| AWS Systems Manager | Secure EC2 administration |
| Amazon CloudWatch | EC2 CPU monitoring and alarm |
| Amazon SNS | Email notifications |
| AWS CloudTrail | AWS management-event auditing |
| Amazon S3 | CloudTrail log storage |
| Amazon GuardDuty | Threat detection |
| Amazon EventBridge | Routes GuardDuty findings to SNS |
| Terraform | Infrastructure as Code |

## Terraform Files

| File | Purpose |
|---|---|
| `provider.tf` | Terraform and AWS provider configuration |
| `main.tf` | VPC, subnet, Internet Gateway and route table |
| `variable.tf` | Input variables |
| `security_group.tf` | EC2 security group |
| `ec2.tf` | Ubuntu EC2 instance |
| `ssm.tf` | IAM role and instance profile for Systems Manager |
| `sns.tf` | SNS topic and email subscription |
| `cloudwatch.tf` | EC2 CPU utilization alarm |
| `cloudtrail.tf` | CloudTrail trail and S3 log bucket configuration |
| `guardduty.tf` | GuardDuty detector and optional protection-feature settings |
| `eventbridge.tf` | EventBridge rule, SNS target and SNS topic policy |
| `output.tf` | Terraform outputs |
| `.gitignore` | Excludes local and sensitive files |
| `.terraform.lock.hcl` | Locks Terraform provider versions |

## Implemented Features

### 1. AWS Infrastructure

- Created a VPC with CIDR `10.0.0.0/16`.
- Created a public subnet with CIDR `10.0.1.0/24`.
- Configured an Internet Gateway and public route table.
- Deployed an Ubuntu 24.04 EC2 instance.
- Configured an encrypted 8 GB GP3 root volume.

### 2. IAM and Systems Manager

- Created an IAM role and EC2 instance profile.
- Attached `AmazonSSMManagedInstanceCore`.
- Configured the instance for management through AWS Systems Manager.

### 3. CloudWatch and SNS

- Configured a CloudWatch alarm for EC2 CPU utilization.
- Alarm threshold: 80%.
- Evaluation periods: 2.
- Metric period: 300 seconds.
- Integrated the alarm with an SNS email subscription.
- Tested the alert workflow and received an email notification.

### 4. CloudTrail and S3

- Configured a multi-Region CloudTrail management-event trail.
- Configured an S3 bucket for CloudTrail log delivery.
- Enabled S3 versioning, server-side encryption (AES256), and Block Public Access.
- Verified CloudTrail log delivery to S3.

### 5. GuardDuty

- Enabled a GuardDuty detector in `ap-south-1` (Mumbai).
- Configured finding publishing frequency to 15 minutes.
- Optional protection features are explicitly configured as disabled in the Terraform configuration.

### 6. EventBridge and SNS Integration

- Created an EventBridge rule to match events with source `aws.guardduty` and detail type `GuardDuty Finding`.
- Configured an SNS topic as the EventBridge target.
- Added an SNS topic policy allowing EventBridge to publish.
- Tested the notification workflow and received an email.

**Notification flow:**

1. GuardDuty generates a security finding.
2. EventBridge receives the finding event.
3. The EventBridge rule matches the event.
4. EventBridge sends the event to the SNS topic.
5. SNS delivers an email notification to the subscribed address.

## Environment

| Setting | Value |
|---|---|
| AWS Region | `ap-south-1` |
| EC2 operating system | Ubuntu 24.04 LTS |
| EC2 instance type | `t3.micro` |
| Terraform AWS provider | `~> 6.0` |
| AWS CLI profile used during development | `terraform-lab` |
| SNS topic | `aws-monitoring-alerts` |
| CloudTrail trail | `aws-security-monitoring-trail` |
| EventBridge rule | `guardduty-findings-to-sns` |

The AWS CLI profile name and region are environment-specific. Update the provider configuration for your own account.

## Prerequisites

- An AWS account with permissions to create the required resources.
- Terraform.
- AWS CLI.
- Git.
- An email address that can confirm the SNS subscription.

## Deploying the Project

Run these commands from the directory containing the Terraform files:

```powershell
terraform init
terraform fmt
terraform validate
terraform plan
```

Review the plan carefully before applying:

```powershell
terraform apply
```

Supply the required `alert_email` variable locally using a `terraform.tfvars` file or another supported Terraform variable method.

Do not commit `terraform.tfvars` if it contains account-specific or sensitive information.

## Useful Verification Commands

Check the GuardDuty detector:

```powershell
aws guardduty list-detectors --region ap-south-1 --profile terraform-lab
```

Check the EventBridge rule:

```powershell
aws events describe-rule --name guardduty-findings-to-sns --region ap-south-1 --profile terraform-lab
```

Check the CloudWatch alarm:

```powershell
aws cloudwatch describe-alarms --alarm-names EC2-High-CPU-Alarm --region ap-south-1 --profile terraform-lab
```

Check CloudTrail status:

```powershell
aws cloudtrail get-trail-status --name aws-security-monitoring-trail --region ap-south-1 --profile terraform-lab
```

## Security and Cost Notes

- Never commit AWS access keys, secret keys, passwords, tokens, or private keys.
- Do not commit Terraform state files or saved plan files.
- Keep local `.tfvars` files out of Git when they contain account-specific or sensitive values.
- Review security group rules and restrict inbound access to trusted sources.
- Use least-privilege IAM permissions.
- Review every Terraform plan before applying it.
- AWS services used by this project may incur charges. Check AWS Billing and current service pricing.
- Stopping EC2 reduces compute charges but EBS storage and other services may continue to incur charges.
- GuardDuty may incur usage-based charges. Review account trial eligibility and pricing before leaving it enabled.

## Current Project Status

### Completed

- Terraform-based AWS networking and EC2 provisioning.
- IAM and Systems Manager configuration.
- CloudWatch CPU alarm and SNS email notification.
- CloudTrail management-event logging and S3 log storage.
- GuardDuty detector activation.
- EventBridge rule and SNS target integration.
- Successful email notification test for GuardDuty findings.

### Potential Future Enhancements

- Filter GuardDuty notifications by finding severity.
- Create CloudWatch dashboards.
- Add Lambda-based automated response actions.
- Integrate AWS Security Hub.
- Add Terraform security scanning and CI/CD using GitHub Actions.

## Repository

GitHub: https://github.com/Logesh-Aws/AWS-Security-Monitoring-Automation-Using-Terraform-project

**Author:** Logeshwaran
