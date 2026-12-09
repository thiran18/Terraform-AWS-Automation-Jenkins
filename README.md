# 🚀 AWS Infrastructure Automation using Terraform & Jenkins

**Automated AWS Infrastructure Provisioning and Destruction using Terraform, Jenkins CI/CD and GitHub Webhooks.**

![AWS](https://img.shields.io/badge/AWS-Cloud-orange?logo=amazonaws)
![Terraform](https://img.shields.io/badge/Terraform-IaC-purple?logo=terraform)
![Jenkins](https://img.shields.io/badge/Jenkins-CI%2FCD-red?logo=jenkins)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu)
![GitHub](https://img.shields.io/badge/GitHub-Source%20Control-black?logo=github)

---

## 📌 Project Overview

This project demonstrates how to automate AWS infrastructure provisioning using **Terraform and Jenkins CI/CD**.

Terraform is used as Infrastructure as Code (IaC) to define and provision AWS resources, while Jenkins automates Terraform execution through a declarative pipeline.

GitHub acts as the source code repository. Whenever a developer pushes changes to GitHub, a webhook triggers the Jenkins pipeline automatically.

The pipeline performs Terraform initialization, formatting, validation, planning, manual approval, infrastructure deployment and destruction.

### 🎯 Project Objectives

- Automate AWS infrastructure provisioning using Terraform.
- Integrate Terraform with Jenkins.
- Configure GitHub SSH authentication.
- Configure GitHub Webhooks for automatic pipeline triggering.
- Provision public and private AWS infrastructure.
- Implement manual approval before infrastructure deployment and destruction.

---

## 🏗️ Architecture

```text
                  Developer
                      |
                      |
                 Git Push
                      |
                      v
              +---------------+
              |    GitHub     |
              |  Repository   |
              +---------------+
                      |
                      |
                GitHub Webhook
                      |
                      v
              +---------------+
              |    Jenkins    |
              |   EC2 Server  |
              +---------------+
                      |
                      v
              +---------------+
              |  Jenkinsfile  |
              +---------------+
                      |
                      v
             +------------------+
             | Terraform Pipeline|
             +------------------+
                      |
          +-----------+-----------+
          |           |           |
          v           v           v
       Checkout     Init       Validate
                      |
                      v
                Terraform Plan
                      |
                      v
               Manual Approval
                      |
                      v
                Terraform Apply
                      |
                      v
              AWS Infrastructure
                      |
                      v
               Manual Approval
                      |
                      v
              Terraform Destroy
```

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Jenkins | CI/CD automation |
| Git & GitHub | Source code management |
| Ubuntu 24.04 | Operating system |
| AWS CLI | AWS command-line interaction |
| SSH | Secure authentication |

---

## ☁️ AWS Infrastructure

All AWS resources are provisioned in the Mumbai region (`ap-south-1`).

### 1. VPC

| Configuration | Value |
|---|---|
| VPC Name | terraformvpc |
| CIDR Block | 10.0.0.0/16 |
| DNS Support | Enabled |
| DNS Hostnames | Enabled |
| Region | ap-south-1 |

### 2. Subnets

| Subnet | CIDR Block | Type |
|---|---|---|
| Public Subnet | 10.0.1.0/24 | Public |
| Private Subnet | 10.0.2.0/24 | Private |

Both subnets are deployed in Availability Zone `ap-south-1b`.

### 3. Internet Gateway

- Creates an Internet Gateway.
- Attaches it to the VPC.
- Provides internet connectivity to the public subnet through the public route table.

### 4. Route Tables

**Public Route Table**
- Associated with the public subnet.
- Default route: `0.0.0.0/0`.
- Routes internet traffic through the Internet Gateway.

**Private Route Table**
- Associated with the private subnet.
- No default internet route is configured.

### 5. Security Groups

**Public EC2 Security Group**

| Port | Protocol | Source |
|---|---|---|
| 22 | TCP | 0.0.0.0/0 |
| 80 | TCP | 0.0.0.0/0 |
| 443 | TCP | 0.0.0.0/0 |
| All | All | Outbound |

**Private EC2 Security Group**

| Port | Protocol | Source |
|---|---|---|
| 22 | TCP | Public EC2 Security Group |
| 80 | TCP | Public EC2 Security Group |
| All | All | Outbound |

### 6. EC2 Instances

Two Ubuntu 24.04 LTS EC2 instances are provisioned.

| Configuration | Public EC2 | Private EC2 |
|---|---|---|
| AMI | Ubuntu 24.04 | Ubuntu 24.04 |
| Instance Type | t3.micro | t3.micro |
| Subnet | Public | Private |
| Root Volume | 10 GB gp3 | 10 GB gp3 |
| Public IP | Yes | No |

Both instances use the existing AWS key pair named `terraform`.

### 7. S3 Bucket

An S3 bucket is provisioned using Terraform.

| Configuration | Value |
|---|---|
| Bucket Name | my-terraform-project-2026-unique-180405 |
| Managed By | Terraform |

---

## ⚙️ Jenkins CI/CD Pipeline

The pipeline is implemented using a declarative `Jenkinsfile`.

### Pipeline Stages

| Stage | Description |
|---|---|
| Checkout | Retrieves Terraform code from GitHub |
| Terraform Init | Initializes Terraform and downloads providers |
| Terraform Format | Checks Terraform code formatting |
| Terraform Validate | Validates Terraform configuration |
| Terraform Plan | Generates an infrastructure execution plan |
| Apply Approval | Requests manual deployment approval |
| Terraform Apply | Provisions AWS infrastructure |
| Destroy Approval | Requests manual destruction approval |
| Verification Wait | Waits 60 seconds for infrastructure verification |
| Terraform Destroy | Destroys provisioned infrastructure |

### Terraform Commands Used

**Initialize Terraform**

```bash
terraform init
```

**Format Terraform files**

```bash
terraform fmt
```

**Validate configuration**

```bash
terraform validate
```

**Generate execution plan**

```bash
terraform plan
```

**Create infrastructure**

```bash
terraform apply --auto-approve
```

**Destroy infrastructure**

```bash
terraform destroy --auto-approve
```

> ⚠️ **Important:** The current Jenkins pipeline contains both Terraform Apply and Terraform Destroy stages. If both manual approvals are granted, the infrastructure will be created and subsequently destroyed in the same pipeline execution. Do not approve destruction if you want to retain the resources.

---

## 🔄 GitHub Webhook Integration

GitHub Webhooks are configured to trigger Jenkins automatically whenever changes are pushed to the repository.

### Webhook Configuration

Navigate to:

`GitHub Repository → Settings → Webhooks → Add Webhook`

**Payload URL**

```text
http://YOUR_JENKINS_PUBLIC_IP:8080/github-webhook/
```

**Content Type**

```text
application/json
```

**Trigger Event**

```text
Just the push event
```

### Jenkins Configuration

Navigate to:

`Jenkins → Terraform-AWS-Pipeline → Configure → Build Triggers`

Enable:

```text
GitHub hook trigger for GITScm polling
```

### Workflow

1. Developer modifies Terraform configuration.
2. Developer pushes changes to GitHub.
3. GitHub sends a webhook notification.
4. Jenkins receives the notification.
5. Jenkins automatically triggers the pipeline.
6. Terraform executes the configured stages.

---

## 🔐 Jenkins Credentials and Authentication

### GitHub SSH Authentication

Jenkins uses SSH authentication to access the GitHub repository.

| Configuration | Value |
|---|---|
| Credential Type | SSH Username with private key |
| Username | git |
| Credential ID | github-ssh-key |
| Authentication | SSH |

The corresponding public key is registered as a GitHub Deploy Key.

### AWS Authentication

The recommended approach is to attach an IAM Role to the Jenkins EC2 instance through an Instance Profile.

This allows Terraform and AWS CLI to access AWS services without storing permanent AWS access keys.

---

## 📂 Project Structure

```text
Terraform-AWS-Automation-Jenkins/
│
├── Jenkinsfile
│
├── main.tf
│
└── README.md
```

### File Description

| File | Description |
|---|---|
| `Jenkinsfile` | Defines the Jenkins CI/CD pipeline |
| `main.tf` | Defines AWS infrastructure resources |
| `README.md` | Project documentation |

---

## 📋 Prerequisites

Before executing this project, ensure the following are available:

- AWS Account.
- Ubuntu EC2 instance for Jenkins.
- Jenkins installed and running.
- Terraform installed on Jenkins server.
- AWS CLI installed.
- Git installed.
- GitHub repository.
- Existing AWS key pair named `terraform`.
- IAM Role with required AWS permissions.

### Verify Installed Tools

```bash
java --version
terraform --version
aws --version
git --version
```

---

## 🚀 Project Execution

### Step 1: Clone the Repository

```bash
git clone git@github.com:thiran18/Terraform-AWS-Automation-Jenkins.git

cd Terraform-AWS-Automation-Jenkins
```

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Validate Configuration

```bash
terraform fmt
terraform validate
```

### Step 4: Generate Terraform Plan

```bash
terraform plan
```

### Step 5: Execute Jenkins Pipeline

1. Open Jenkins Dashboard.
2. Select `Terraform-AWS-Pipeline`.
3. Click Build Now, or push a change to GitHub to trigger it automatically.
4. Monitor pipeline execution.
5. Review the Terraform plan.
6. Approve deployment when appropriate.

### Step 6: Verify AWS Resources

Open AWS Management Console and verify:

- VPC
- Subnets
- Internet Gateway
- Route Tables
- Security Groups
- EC2 Instances
- S3 Bucket

### Step 7: Destroy Infrastructure

Use the Jenkins destruction approval only when you intend to delete the infrastructure.

Alternatively, run:

```bash
terraform destroy
```

---

## ⚠️ Important Considerations

1. The AWS key pair named `terraform` must already exist in `ap-south-1`.
2. S3 bucket names must be globally unique.
3. The private subnet does not have a NAT Gateway or internet route.
4. Restrict public SSH access to trusted IP addresses before production use.
5. Terraform currently uses local state unless a remote backend is configured.
6. Never upload private SSH keys or Terraform state files to GitHub.
7. Review Terraform plans before approving infrastructure changes.
8. AWS resources may incur charges while they exist. Verify billing and destroy resources when they are no longer needed.
9. The Jenkins webhook endpoint should use HTTPS and appropriate authentication in production.

---

## 🔮 Future Improvements

- Separate Apply and Destroy into independent Jenkins jobs.
- Implement Dev, QA and Production environments.
- Implement Terraform modules.
- Configure remote state management using S3.
- Add Terraform security scanning.
- Configure Jenkins Agents.
- Implement approval-based production deployment.
- Integrate automated notifications.
- Implement monitoring and rollback strategies.

---

## 🎓 Learning Outcomes

Through this project, I gained practical experience with:

- Infrastructure as Code using Terraform.
- AWS VPC and networking.
- Public and private subnet architecture.
- EC2 provisioning.
- Security Group configuration.
- S3 bucket provisioning.
- Jenkins Declarative Pipeline.
- GitHub SSH authentication.
- GitHub Webhook integration.
- CI/CD automation.
- Terraform infrastructure deployment and destruction.

---

## 👨‍💻 Author

**Thiran**

GitHub: [@thiran18](https://github.com/thiran18)

Project Repository: [Terraform-AWS-Automation-Jenkins](https://github.com/thiran18/Terraform-AWS-Automation-Jenkins)

---

⭐ If you find this project useful, consider giving the repository a star!

**Project:** AWS Infrastructure Automation using Terraform and Jenkins  
**Cloud Provider:** Amazon Web Services  
**IaC Tool:** Terraform  
**CI/CD Tool:** Jenkins  
**Source Control:** GitHub
