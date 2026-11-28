# AWS Security & Monitoring Automation Using Terraform

An Infrastructure as Code (IaC) project that provisions AWS infrastructure and demonstrates security monitoring and alerting on Amazon Web Services using Terraform.

## Project Overview

This project provisions a small AWS environment and implements monitoring and security visibility. It uses Amazon CloudWatch to monitor EC2 CPU utilization, Amazon SNS to send email alerts, AWS Systems Manager (SSM) to manage the EC2 instance without opening SSH access, and AWS CloudTrail to record AWS management activity and deliver logs to a dedicated Amazon S3 bucket.

The infrastructure is managed through Terraform. The project is being developed in phases, with GuardDuty threat detection planned as the next enhancement.

## Project Objectives

- Provision AWS networking and compute resources using Terraform.
- Restrict inbound access through an EC2 security group.
- Configure IAM permissions and an instance profile for Systems Manager.
- Manage the EC2 instance through Systems Manager Run Command.
- Monitor EC2 CPU utilization with CloudWatch.
- Send alarm and recovery notifications through Amazon SNS.
- Record AWS management events using a multi-Region CloudTrail trail.
- Store CloudTrail logs in a dedicated S3 bucket with encryption, versioning and public-access blocking.
- Add GuardDuty foundational threat detection after reviewing trial eligibility and costs.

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


                   AWS Management Events
                              |
                         AWS CloudTrail
                    Multi-Region Management Trail
                              |
                         Amazon S3
                  Encrypted CloudTrail Log Bucket
```

## AWS Resources and Terraform Files

| File | Purpose |
|---|---|
| `provider.tf` | Terraform and AWS provider configuration |
| `main.tf` | Core VPC and networking resources |
| `variable.tf` | Input variable declarations |
| `security_group.tf` | EC2 security group rules |
| `ec2.tf` | EC2 instance configuration |
| `output.tf` | Terraform output values |
| `sns.tf` | SNS topic and email subscription |
| `cloudwatch.tf` | CloudWatch CPU utilization alarm |
| `ssm.tf` | IAM role, policy attachment and instance profile for Systems Manager |
| `cloudtrail.tf` | Dedicated S3 bucket, bucket security settings, bucket policy and CloudTrail trail |
| `guardduty.tf` | GuardDuty detector and optional protection-feature configuration; currently in progress and not applied |
| `.terraform.lock.hcl` | Locks selected provider dependency versions |
| `.gitignore` | Excludes local and sensitive Terraform files |

## Technologies Used

- **Amazon Web Services:** VPC, subnet, Internet Gateway, EC2, IAM, Systems Manager, CloudWatch, SNS, CloudTrail, S3 and planned GuardDuty
- **Terraform:** Infrastructure as Code
- **Ubuntu 24.04:** EC2 operating system
- **AWS CLI:** AWS resource management and Systems Manager operations
- **PowerShell:** Local command-line environment
- **stress-ng:** Controlled CPU load generation for alarm testing
- **Git and GitHub:** Source control

## Prerequisites

Before deploying, make sure you have:

1. An AWS account with permissions to create and manage the resources defined in the Terraform files.
2. Terraform installed.
3. AWS CLI installed and configured.
4. Git installed.
5. A confirmed email address for the SNS subscription.

Configure an AWS CLI profile before running Terraform. The profile name and AWS region below are examples; change them to match your environment.

```powershell
aws configure --profile terraform-lab
aws sts get-caller-identity --profile terraform-lab
```

Never put AWS access keys, secret keys, passwords or other credentials in this repository.

## Clone the Repository

```powershell
git clone git@github.com:Logesh-Aws/AWS-Security-Monitoring-Automation-Using-Terraform-project.git
cd AWS-Security-Monitoring-Automation-Using-Terraform-project
```

If you use HTTPS instead of SSH, use the repository's HTTPS URL from GitHub.

## Configure Terraform

Review the `.tf` files and update environment-specific values for your AWS account and region.

The local `terraform.tfvars` file is intentionally excluded from Git. Create your own local `terraform.tfvars` using the declarations in `variable.tf`. Do not commit it if it contains account-specific or sensitive values.

Initialize Terraform:

```powershell
terraform init
```

Format and validate the configuration:

```powershell
terraform fmt
terraform validate
```

Review proposed infrastructure changes:

```powershell
terraform plan
```

Only deploy after reviewing the plan:

```powershell
terraform apply
```

Do not run `terraform apply` without reviewing the proposed changes first.

## Monitoring and Alert Testing

### 1. Confirm the SNS subscription

Confirm the email subscription using the confirmation message sent by AWS. Email notifications will not be delivered until the subscription is confirmed.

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

### 3. Manage the EC2 instance using Systems Manager

The EC2 instance must be running and registered as an online managed node in Systems Manager before sending Run Command requests.

Example command to install `stress-ng` on Ubuntu:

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

With a five-minute metric period and two evaluation periods, allow sufficient time for CloudWatch to evaluate the incoming metrics.

When CPU utilization breaches the threshold, the alarm should enter the `ALARM` state and SNS should send an email to the confirmed subscription. When CPU utilization returns to normal, the alarm can return to `OK` and send a recovery notification if `ok_actions` is configured.

To stop the stress process early:

```powershell
aws ssm send-command `
  --instance-ids "<EC2_INSTANCE_ID>" `
  --document-name "AWS-RunShellScript" `
  --parameters 'commands=["sudo pkill -TERM -x stress-ng || true"]' `
  --profile terraform-lab `
  --region ap-south-1
```

## CloudTrail and S3 Log Storage

The project configures a multi-Region CloudTrail trail to record management events and deliver log files to a dedicated S3 bucket.

The S3 bucket configuration includes:

- Server-side encryption using SSE-S3 (AES256).
- Bucket versioning.
- S3 Block Public Access settings.
- A bucket policy that allows CloudTrail to check the bucket ACL and write log objects.

The trail's logging status was verified, and an actual compressed CloudTrail log object (`.json.gz`) was observed in the S3 bucket in the Mumbai Region.

Check the trail status:

```powershell
aws cloudtrail get-trail-status `
  --name aws-security-monitoring-trail `
  --profile terraform-lab `
  --region ap-south-1 `
  --output json
```

List delivered log objects:

```powershell
aws s3 ls s3://<YOUR_CLOUDTRAIL_BUCKET>/ `
  --recursive `
  --profile terraform-lab `
  --region ap-south-1
```

Replace the bucket placeholder with the bucket name configured in your Terraform files.

## GuardDuty – Planned / In Progress

A `guardduty.tf` configuration has been drafted for a foundational GuardDuty detector and explicit disabled settings for optional protection features.

**GuardDuty has not been applied or enabled as part of the current project deployment.** Before enabling it:

1. Check free-trial eligibility in the AWS account and Region.
2. Review the current GuardDuty pricing for the Mumbai Region.
3. Review the Terraform plan and confirm optional protection features are disabled.
4. Understand that foundational GuardDuty detection can become chargeable after the eligible trial.
5. Plan to disable the detector before the trial expires if ongoing charges are not desired.

A free trial is not a guarantee of permanent zero cost. Check AWS Billing and the GuardDuty Usage page.

## Security and Repository Hygiene

This repository intentionally excludes local Terraform data and environment-specific variable files.

The `.gitignore` file should exclude:

- `.terraform/`
- `*.tfstate` and `*.tfstate.*`
- `*.tfvars` and `*.tfvars.json`
- Local environment files such as `.env`
- Private key files such as `*.pem` and `*.key`

The `.terraform.lock.hcl` file should be committed to help keep provider selections consistent.

Important security practices:

- Never commit AWS credentials, private keys, passwords, tokens or secrets.
- Do not commit Terraform state files. State can contain sensitive infrastructure data.
- Keep `terraform.tfvars` local when it contains account-specific or sensitive values.
- Restrict security group access to only the sources and ports required.
- Review Terraform plans before applying changes.
- Use least-privilege IAM permissions.
- Review staged files before every Git commit.

## Cost Considerations

AWS resources may incur charges. Examples relevant to this project include:

- EC2 compute charges while the instance is running.
- EBS storage charges that continue while an EC2 instance is stopped.
- S3 storage and request charges for CloudTrail log objects.
- CloudTrail charges for certain event types or additional copies, depending on usage and current AWS pricing.
- CloudWatch alarm and metric charges depending on pricing and free-tier eligibility.
- SNS charges depending on notification volume and current pricing.
- GuardDuty usage-based charges after any applicable free trial.

The EC2 instance was stopped after testing to avoid ongoing compute charges. Its EBS volume remains allocated, so storage charges can continue. Other services may also incur usage-based charges while the instance is stopped.

Review AWS Billing and Cost Explorer for actual charges. Do not assume that stopping EC2 makes the entire project cost-free.

## Cleanup

When the project is complete and you no longer need the infrastructure, first review the Terraform destroy plan:

```powershell
terraform plan -destroy
```

Only if you intend to remove all Terraform-managed resources and have backed up any required data, run:

```powershell
terraform destroy
```

Read the plan carefully before confirming. Destroying resources can permanently delete infrastructure and data. Do not manually delete resources managed by Terraform unless you understand the effect on Terraform state.

## Current Project Status

### Completed and tested

- Terraform-managed VPC, subnet, Internet Gateway and security group.
- EC2 Ubuntu instance and encrypted EBS volume.
- IAM role and instance profile for Systems Manager.
- Systems Manager connectivity and Run Command management.
- SNS email subscription and notification delivery.
- CloudWatch CPU alarm with an 80% threshold.
- Controlled CPU stress test that triggered the alarm.
- Successful receipt of the CPU threshold notification email.
- Dedicated CloudTrail S3 bucket with encryption, versioning and public-access blocking.
- Multi-Region CloudTrail management-event trail.
- Successful CloudTrail log delivery verified by the presence of a `.json.gz` object in S3.
- EC2 instance stopped after testing to reduce compute charges.

### In progress

- GuardDuty Terraform configuration. It has not been applied or enabled.

### Future enhancements

- Complete and test GuardDuty after reviewing trial eligibility and costs.
- Integrate security findings with EventBridge and SNS.
- Add expanded CloudWatch logging and dashboards.
- Add Lambda-based security event automation.
- Add DevSecOps and CI/CD integration.

## Repository

GitHub: [AWS Security Monitoring Automation Using Terraform](https://github.com/Logesh-Aws/AWS-Security-Monitoring-Automation-Using-Terraform-project)

---

**Author:** Logeshwaran  
**Project:** AWS Security & Monitoring Automation Using Terraform
