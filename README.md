# AWS Security & Monitoring Automation Using Terraform

An Infrastructure as Code (IaC) project that provisions AWS infrastructure and demonstrates EC2 monitoring with Amazon CloudWatch and email notifications through Amazon SNS.

## Project Overview

This project uses Terraform to deploy a basic AWS environment and configure monitoring for an EC2 instance. A CloudWatch alarm monitors the instance's CPU utilization. When CPU utilization crosses the configured threshold, the alarm publishes a notification to an SNS topic, which delivers an email to the confirmed subscription address.

The project also configures an IAM role and instance profile for AWS Systems Manager (SSM), allowing the EC2 instance to be managed without opening an SSH connection.

## Objectives

- Provision AWS networking and compute resources using Terraform.
- Apply a security group to control inbound access.
- Configure IAM permissions for EC2 Systems Manager access.
- Use Systems Manager Run Command to manage the EC2 instance.
- Monitor EC2 CPU utilization with CloudWatch.
- Send alarm and recovery notifications through Amazon SNS.
- Validate the monitoring workflow with a controlled CPU stress test.

## Architecture

```text
                         AWS Region
                         ap-south-1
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
                 AWS Systems Manager (SSM)

              EC2 CPU Utilization Metric
                              |
                       Amazon CloudWatch
                         CPU Alarm
                       Threshold: 80%
                              |
                         Amazon SNS
                              |
                     Email Notification
```

## AWS Resources

The Terraform configuration in this repository is organized across the following files:

| File | Purpose |
|---|---|
| `provider.tf` | Terraform and AWS provider configuration |
| `main.tf` | Core networking resources |
| `variable.tf` | Input variable declarations |
| `security_group.tf` | EC2 security group rules |
| `ec2.tf` | EC2 instance configuration |
| `output.tf` | Terraform output values |
| `sns.tf` | SNS topic and email subscription configuration |
| `cloudwatch.tf` | CloudWatch CPU utilization alarm |
| `ssm.tf` | IAM role, policy attachment and instance profile for Systems Manager |
| `.terraform.lock.hcl` | Locks selected provider dependency versions |
| `.gitignore` | Excludes local and sensitive Terraform files |

> Resource names and values may vary if you customize the Terraform configuration.

## Technologies Used

- **Amazon Web Services (AWS):** VPC, subnet, Internet Gateway, EC2, IAM, Systems Manager, CloudWatch and SNS
- **Terraform:** Infrastructure as Code
- **Ubuntu 24.04:** EC2 operating system
- **AWS CLI:** AWS resource and Systems Manager operations
- **PowerShell:** Local command-line environment
- **stress-ng:** Controlled CPU load generation for alarm testing
- **Git and GitHub:** Source control

## Prerequisites

Before deploying, make sure you have:

1. An AWS account with permissions to create and manage the resources defined in the Terraform files.
2. Terraform installed.
3. AWS CLI installed and configured.
4. Git installed (optional, for cloning the repository).
5. A confirmed email address for the SNS subscription.

Configure an AWS CLI profile before running Terraform. The profile name and AWS region used in the commands below are examples; change them to match your environment.

```powershell
aws configure --profile terraform-lab
aws sts get-caller-identity --profile terraform-lab
```

Do not put AWS access keys, secret keys, passwords or other credentials in this repository.

## Clone the Repository

```powershell
git clone git@github.com:Logesh-Aws/AWS-Security-Monitoring-Automation-Using-Terraform-project.git
cd AWS-Security-Monitoring-Automation-Using-Terraform-project
```

If you use HTTPS instead of SSH, clone using the repository's HTTPS URL from GitHub.

## Configure Terraform

Review the `.tf` files and update any environment-specific values for your AWS account and region.

The local `terraform.tfvars` file is intentionally excluded from Git. Create your own `terraform.tfvars` using the variable declarations in `variable.tf`. Do not commit this file if it contains account-specific or sensitive values.

Initialize Terraform:

```powershell
terraform init
```

Format and validate the configuration:

```powershell
terraform fmt
terraform validate
```

Review the proposed infrastructure changes:

```powershell
terraform plan
```

If the plan is correct, deploy:

```powershell
terraform apply
```

Review the outputs printed by Terraform after the apply completes.

## Monitoring and Alert Testing

### 1. Confirm the SNS subscription

Check the email address used by the SNS subscription and confirm the subscription using the confirmation email sent by AWS. The email subscription must be confirmed before notifications can be delivered.

### 2. Check the CloudWatch alarm

The project configures a CloudWatch alarm for the EC2 `CPUUtilization` metric.

- Metric namespace: `AWS/EC2`
- Metric: `CPUUtilization`
- Threshold: 80%
- Evaluation periods: 2
- Period: 300 seconds (5 minutes)
- Notification actions: SNS topic for alarm and recovery notifications

Check the alarm state:

```powershell
aws cloudwatch describe-alarms `
  --alarm-names "EC2-High-CPU-Alarm" `
  --profile terraform-lab `
  --region ap-south-1 `
  --output table
```

Change the profile and region if your configuration uses different values.

### 3. Use Systems Manager to install stress-ng

The EC2 instance must be online and registered with Systems Manager. The instance role must allow Systems Manager access.

Example Run Command to install `stress-ng` on Ubuntu:

```powershell
aws ssm send-command `
  --instance-ids "<EC2_INSTANCE_ID>" `
  --document-name "AWS-RunShellScript" `
  --parameters 'commands=["sudo apt-get update -y && sudo apt-get install -y stress-ng"]' `
  --profile terraform-lab `
  --region ap-south-1
```

### 4. Run a controlled CPU test

Only run a CPU stress test on an instance you own or are authorized to test. The following example runs for a maximum of 11 minutes:

```powershell
aws ssm send-command `
  --instance-ids "<EC2_INSTANCE_ID>" `
  --document-name "AWS-RunShellScript" `
  --parameters 'commands=["sudo stress-ng --cpu 2 --timeout 11m --metrics-brief"]' `
  --profile terraform-lab `
  --region ap-south-1
```

CloudWatch metric publication and alarm evaluation take time. With a five-minute period and two evaluation periods, allow sufficient time for the alarm to evaluate the incoming metrics.

When the CPU threshold is breached, the alarm should enter the `ALARM` state and SNS should send an email to the confirmed subscription. When CPU utilization returns to normal, the alarm can return to `OK` and send a recovery notification if the `ok_actions` configuration is enabled.

To stop the stress process early, if required:

```powershell
aws ssm send-command `
  --instance-ids "<EC2_INSTANCE_ID>" `
  --document-name "AWS-RunShellScript" `
  --parameters 'commands=["sudo pkill -TERM -x stress-ng || true"]' `
  --profile terraform-lab `
  --region ap-south-1
```

## Security and Repository Hygiene

This repository intentionally excludes local Terraform data and environment-specific variable files.

The `.gitignore` file excludes items such as:

- `.terraform/`
- `*.tfstate` and `*.tfstate.*`
- `*.tfvars` and `*.tfvars.json`
- local environment files
- private key files

The `.terraform.lock.hcl` file is retained to help keep provider selections consistent.

**Important security practices:**

- Never commit AWS credentials, private keys, passwords, tokens or secrets.
- Do not commit Terraform state files. State can contain sensitive infrastructure data.
- Keep `terraform.tfvars` local when it contains account-specific or sensitive values.
- Restrict security group access to only the sources and ports required.
- Review Terraform plans before applying changes.
- Use least-privilege IAM permissions.

## Cost Considerations

AWS resources may incur charges. In particular:

- EC2 incurs compute charges while running.
- EBS volumes can continue to incur storage charges while an EC2 instance is stopped.
- Public IPv4 addresses, CloudWatch metrics/alarms, SNS usage, and other services may have charges depending on AWS pricing and account eligibility.
- GuardDuty, CloudTrail data events, S3 storage and data transfer can incur additional charges if added in future phases.

Stop or remove resources when they are no longer needed, while preserving any Terraform state required to manage them. Review AWS Billing and Cost Explorer for actual charges.

## Cleanup

When you have finished the project and no longer need the infrastructure, review the Terraform plan and use Terraform to destroy resources managed by this configuration:

```powershell
terraform plan -destroy
terraform destroy
```

Read the plan carefully before confirming. This permanently deletes managed resources and may delete data stored on them. Back up any data you need first. Do not manually delete resources that Terraform still manages unless you understand how that affects Terraform state.

## Current Project Status

Completed and tested:

- Terraform-managed AWS network and EC2 infrastructure
- IAM role and instance profile for Systems Manager
- Systems Manager connectivity to the EC2 instance
- SNS email subscription and notification delivery
- CloudWatch CPU alarm with an 80% threshold
- Controlled CPU stress test that triggered the alarm
- Successful receipt of the CPU threshold notification email

Planned future enhancements:

- AWS CloudTrail activity monitoring
- Amazon GuardDuty threat detection
- Lambda-based security event automation
- Expanded CloudWatch logging and dashboards
- DevSecOps and CI/CD integration

These enhancements are planned work and are not represented as already deployed by the current Terraform configuration.

## Repository

GitHub: [AWS Security Monitoring Automation Using Terraform](https://github.com/Logesh-Aws/AWS-Security-Monitoring-Automation-Using-Terraform-project)

---

**Author:** Logeshwaran  
**Project:** AWS Security & Monitoring Automation Using Terraform
