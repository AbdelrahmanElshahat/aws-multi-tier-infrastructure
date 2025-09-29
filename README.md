# 🏗️ AWS Multi-Tier Infrastructure with Terraform & Ansible

<div align="center">

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Ansible](https://img.shields.io/badge/ansible-%231A1918.svg?style=for-the-badge&logo=ansible&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)

**Enterprise-grade AWS infrastructure with custom Terraform modules, Ansible automation, and bastion host security**

</div>

## 📋 Table of Contents

- [🎯 Overview](#-overview)
- [🏛️ Architecture](#️-architecture)
- [🚀 Features](#-features)
- [📦 Project Structure](#-project-structure)
- [⚡ Quick Start](#-quick-start)
- [🔧 Configuration](#-configuration)
- [🔐 Security](#-security)
- [📊 Monitoring](#-monitoring)
- [🧪 Testing](#-testing)
- [🤝 Contributing](#-contributing)

## 🎯 Overview

This project demonstrates **Infrastructure as Code (IaC)** best practices using Terraform to provision a complete AWS environment with:

- 🌐 **Multi-tier VPC** with public/private subnets
- ⚖️ **Dual Load Balancers** (public & private)
- 🖥️ **Auto-configured EC2 instances** via Ansible
- 🔒 **Bastion host security** for private access
- 📦 **Remote state management** in S3
- 🏷️ **Workspace isolation** (dev environment)

## 🏛️ Architecture

```mermaid
graph TB
    Internet([🌐 Internet]) --> IGW[Internet Gateway]
    IGW --> PublicALB[🔄 Public ALB]
    
    subgraph "🏢 VPC (10.0.0.0/16)"
        subgraph "🌍 Public Subnets"
            PublicALB --> Proxy1[🛡️ Proxy-1<br/>10.0.1.x]
            PublicALB --> Proxy2[🛡️ Proxy-2<br/>10.0.2.x]
        end
        
        subgraph "🔒 Private Subnets"
            Proxy1 -.-> PrivateALB[🔄 Private ALB]
            Proxy2 -.-> PrivateALB
            PrivateALB --> Backend1[🖥️ Backend-1<br/>10.0.3.x]
            PrivateALB --> Backend2[🖥️ Backend-2<br/>10.0.4.x]
        end
        
        NAT[🌐 NAT Gateway] --> Backend1
        NAT --> Backend2
    end
    
    S3[(📦 S3 Bucket<br/>State & Logs)]
    
    style PublicALB fill:#e1f5fe
    style PrivateALB fill:#f3e5f5
    style Proxy1 fill:#e8f5e8
    style Proxy2 fill:#e8f5e8
    style Backend1 fill:#fff3e0
    style Backend2 fill:#fff3e0
```

### 🔄 Traffic Flow

1. **External Traffic**: `Internet → Public ALB → Proxy Instances`
2. **Internal Traffic**: `Proxy Instances → Private ALB → Backend Instances`
3. **Management Access**: `Bastion Host → Private Instances (SSH)`
4. **Outbound Traffic**: `Private Instances → NAT Gateway → Internet`

## 🚀 Features

### 🏗️ Infrastructure Components

| Component | Description | Count |
|-----------|-------------|-------|
| 🌐 **VPC** | Custom VPC with DNS support | 1 |
| 🏠 **Subnets** | Public (2) + Private (2) across AZs | 4 |
| ⚖️ **Load Balancers** | Public ALB + Private ALB | 2 |
| 🖥️ **EC2 Instances** | Proxy (2) + Backend (2) | 4 |
| 🔒 **Security Groups** | Layered security (4 groups) | 4 |
| 🌐 **NAT Gateway** | Internet access for private subnets | 1 |
| 📦 **S3 Bucket** | Logs and state storage | 1 |

### ⚡ Automation Features

- 🔧 **Terraform Workspaces**: Isolated `dev` environment
- 🤖 **Ansible Integration**: Automated server configuration
- 🔑 **Auto-generated multi-tier-apps**: Secmulti-tier-app management
- 📊 **Health Monitoring**: ALB health checks
- 📝 **IP Inventory**: Auto-generated IP lists

## 📦 Project Structure

```
multi-tier-app/
├── 📁 modules/                    # Custom Terraform modules
│   ├── 🌐 vpc/                   # VPC, subnets, security groups
│   ├── 🖥️ Ec2/                   # EC2 instances with data sources
│   ├── ⚖️ ALB/                   # Application Load Balancers
│   └── 📦 s3/                    # S3 bucket configuration
├── 🤖 ansible/                   # Ansible automation
│   ├── 📋 inventory.tpl          # Dynamic inventory template
│   ├── 📖 playbook.yml           # Server configuration
│   └── ⚙️ ansible.cfg            # Ansible settings
├── 📄 templates/                 # Template files
│   └── 📝 ips.tpl               # IP list template
├── 📸 screenshots/               # Documentation screenshots
├── 🔧 main.tf                   # Main infrastructure
├─multi-tier-apppair.tf                # multi-tier-app generation
├── 💾 backend.tf                # Remote state configuration
├── 📋 variables.tf              # Input variables
├── 📤 outputs.tf                # Output values

```

## ⚡ Quick Start

### 📋 Prerequisites

- ✅ **AWS CLI** configured with appropriate credentials
- ✅ **Terraform** >= 1.0 installed
- ✅ **Ansible** installed for automation
- ✅ **SSH client** for bastion access

### 🚀 Deployment Steps

1. **📥 Clone the repository**

   ```bash
   git clone https://github.com/AbdelrahmanElshahat/aws-multi-tier-infrastructure.git
   cd aws-multi-tier-infrastructure
   ```

2. **🪣 Create S3 bucket for remote state**

```bash
   aws s3 mb s3://multi-tier-app-terraform-state-bucket-12345 --region us-east-1
```

3. **⚙️ Configure variables**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

4. **🏗️ Deploy infrastructure**

   ```bash

   terraform init
   terraform plan
   terraform apply
   ```

5. **✅ Verify deployment**

   ```bash
   # Test public ALB
   curl http://$(terraform output -raw public_alb_dns_name)
   
   # Check generated files
   cat all-ips.txt
   cat ansible/inventory
   ```

## 🔧 Configuration

### 📝 terraform.tfvars

```hcl
aws_region         = "us-east-1"
environment        = "dev"
project_name       = "multi-tier-app"
vpc_cidr          = "10.0.0.0/16"
public_subnets    = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnets   = ["10.0.3.0/24", "10.0.4.0/24"]
availability_zones = ["us-east-1a", "us-east-1b"]
instance_type     = "t3.micro"
```

### 🔄 Optional: Workspace Management

```bash
# Create and use dev workspace (optional)
terraform workspace new dev
terraform workspace select dev

# List workspaces
terraform workspace list
```

## 🔐 Security

### 🛡️ Security Groups

| Group | Purpose | Inbound Rules |
|-------|---------|---------------|
| **Public ALB** | Internet-facing LB | HTTP/HTTPS from 0.0.0.0/0 |
| **Proxy** | Bastion hosts | HTTP from Public ALB, SSH from anywhere |
| **Private ALB** | Internal LB | HTTP from Proxy SG |
| **Backend** | Private servers | HTTP from Private ALB, SSH from Proxy SG |

### 🔑 SSH Access Patterns

```bash
# Direct access to proxy (bastion)
ssh -i multi-tier-app.pem ec2-user@<PROXY_PUBLIC_IP>

# Jump to private instance
ssh -i multi-tier-app.pem -J ec2-user@<PROXY_IP> ec2-user@<PRIVATE_IP>

# Two-step access
scp -i multi-tier-app.pem multi-tier-app.pem ec2-user@<PROXY_IP>:~/.ssh/
ssh -i multi-tier-app.pem ec2-user@<PROXY_IP>
ssh -i ~/.ssh/multi-tier-app.pem ec2-user@<PRIVATE_IP>
```

## 📊 Monitoring

### 🏥 Health Checks

```bash
# Check ALB target health
aws elbv2 describe-target-health --target-group-arn <TARGET_GROUP_ARN>

# Test load balancing
for i in {1..10}; do 
  curl -s http://<ALB_DNS>/ | grep -o "proxy-[0-9]"
done
```

### 📈 Outputs

After deployment, you'll receive:

```bash
vpc_id = "vpc-xxxxxxxxx"
public_alb_dns_name = "multi-tier-app-public-alb-xxx.us-east-1.elb.amazonaws.com"
private_alb_dns_name = "internal-multi-tier-app-private-alb-xxx.us-east-1.elb.amazonaws.com"
proxy_instance_ips = ["x.x.x.x", "y.y.y.y"]
backend_instance_ips = ["10.0.3.x", "10.0.4.x"]
s3_bucket_name = "multi-tier-app-dev-logs"
```

## 🤖 Ansible Configuration

### 📋 How Ansible Works in This Project

**Ansible automatically configures all servers through the bastion host:**

1. **Inventory Generation**: Terraform creates dynamic inventory with bastion configuration
2. **Connection Flow**: 
   - **Proxy instances**: Direct SSH connection
   - **Backend instances**: SSH through bastion using ProxyCommand
3. **Automated Tasks**: Apache installation, service management, custom pages

### 🔗 Connection Architecture

```

Your Machine → Ansible → SSH Tunnel → Target Instance

For Proxy (Direct):
Ansible ──SSH──> Proxy Instance (Public IP)

For Backend (Via Bastion):
Ansible ──SSH──> Bastion Host ──SSH──> Backend Instance (Private IP)
```

### 📝 Key Ansible Files

| File | Purpose |
|------|----------|
| `inventory.tpl` | Template for dynamic inventory generation |
| `playbook.yml` | Main configuration playbook |
| `ansible.cfg` | SSH connection settings |
| `install-nginx.yml` | Example additional software installation |

### 🔧 ProxyCommand Explanation

```ini
# In inventory file
[backend:vars]
ansible_ssh_common_args=-o ProxyCommand="ssh -W %h:%p -q ec2-user@BASTION_IP -i ../multi-tier-app.pem"
```

**What this does:**

- `-W %h:%p`: Forward connection to target host:port
- `-q`: Quiet mode (suppress output)
- `%h`: Gets replaced with backend IP (10.0.3.x)
- `%p`: Gets replaced with SSH port (22)

### 🚀 Running Ansible Manually

```bash
# Test connectivity
cd ansible
ansible all -i inventory -m ping

# Run main playbook
ansible-playbook -i inventory playbook.yml

# Install additional software
ansible-playbook -i inventory install-nginx.yml

# Run on specific group
ansible-playbook -i inventory playbook.yml --limit backend
```

## 🧪 Testing

### 🔍 Infrastructure Tests

```bash
# Validate Terraform
terraform validate
terraform fmt -check

# Test Ansible connectivity
cd ansible
ansible all -i inventory -m ping

# Install additional software
ansible-playbook -i inventory install-nginx.yml
```

### 🌐 Application Tests

```bash
# Test public endpoint
curl -I http://<PUBLIC_ALB_DNS>/

# Test from proxy to private ALB
ssh -i multi-tier-app.pem ec2-user@<PROXY_IP>
curl -I http://<PRIVATE_ALB_DNS>/
```



## 🧹 Cleanup

```bash
# Destroy infrastructure
terraform destroy

# Clean up S3 bucket (if needed)
aws s3 rb s3://iti-terraform-state-bucket-12345 --force
```

## 🤝 Contributing

1. 🍴 Fork the repository
2. 🌿 Create a feature branch (`git checkout -b feature/amazing-feature`)
3. 💾 Commit your changes (`git commit -m 'Add amazing feature'`)
4. 📤 Push to the branch (`git push origin feature/amazing-feature`)
5. 🔄 Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Built with ❤️ using Terraform, AWS, and Ansible**

![Made with Terraform](https://img.shields.io/badge/Made%20with-Terraform-623CE4?style=flat-square&logo=terraform)
![Powered by AWS](https://img.shields.io/badge/Powered%20by-AWS-FF9900?style=flat-square&logo=amazon-aws)
![Automated with Ansible](https://img.shields.io/badge/Automated%20with-Ansible-EE0000?style=flat-square&logo=ansible)

</div>