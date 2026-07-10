# Terraform Ansible Controller Setup

This repository provisions an **Ansible Controller** and multiple **Worker Nodes** on AWS using **Terraform**. It automates:

- AWS infrastructure provisioning
- SSH key distribution
- Dynamic Ansible inventory generation
- Controller configuration
- Ansible connectivity setup

---

# Architecture

```text
                  +----------------------+
                  |   Terraform (Local)  |
                  +----------+-----------+
                             |
                             |
                  Creates AWS Infrastructure
                             |
        +--------------------+--------------------+
        |                                         |
+----------------------+                +----------------------+
|  Ansible Controller  |                |    Worker Nodes      |
|      EC2 Instance    |<-------------->|    EC2 Instances     |
+----------------------+     SSH         +----------------------+
        |
        |
  hosts.cfg + SSH Key
        |
        |
 Runs Ansible Playbooks
```

---

# Prerequisites

Before getting started, ensure you have:

- Terraform >= 1.x
- AWS CLI configured
- An AWS account
- SSH installed
- Git installed

---

# Getting Started

## 1. Clone the Repository

```bash
git clone https://github.com/<your-username>/terraform-ansible-controller.git
cd terraform-ansible-controller
```

---

## 2. Generate an SSH Key Pair

Generate the SSH key in the project root (same directory as `main.tf`).

```bash
ssh-keygen -t rsa -b 4096 -f master
```

This creates:

```
master       (Private Key)
master.pub   (Public Key)
```

> **Note:** Never commit these files to Git. They should already be excluded in `.gitignore`.

---

## 3. Create Required Directories

Terraform expects the following directory structure:

```bash
mkdir -p ansible
mkdir -p templates
```

Place your inventory template inside:

```
templates/hosts.tpl
```

---

## 4. Update Terraform Variables

Modify `variables.tf` as required.

| Variable | Description |
|----------|-------------|
| `ami_id` | Ubuntu AMI ID for your AWS Region |
| `instance_type` | Example: `t3.micro` |
| `key_name` | AWS Key Pair Name (must match `master`) |
| `server_count` | Number of worker nodes |

---

## 5. Update the VPC ID

In `main.tf`, replace:

```hcl
vpc_id = "vpc-xxxxxxxx"
```

with your actual VPC ID.

Find your VPC ID using the AWS CLI:

```bash
aws ec2 describe-vpcs --region ap-south-1
```

Or navigate to:

```
AWS Console
→ VPC
→ Your VPCs
```

---

## 6. Initialize Terraform

```bash
terraform init
```

---

## 7. Apply the Configuration

```bash
terraform apply
```

Terraform will automatically:

- Upload the SSH public key
- Create the Ansible Controller
- Create Worker Nodes
- Generate `ansible/hosts.cfg`
- Copy the inventory file to the controller
- Copy the SSH private key to the controller
- Configure Ansible
- Disable host key checking

---

## 8. Connect to the Controller

```bash
ssh -i master ubuntu@<controller_public_ip>
```

Replace:

```
<controller_public_ip>
```

with the public IP displayed after `terraform apply`.

---

## 9. Verify Ansible Connectivity

Run the following command from the controller:

```bash
ansible -i /home/ubuntu/hosts.cfg all -m ping
```

Expected output:

```text
<worker-ip> | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

---

# Project Structure

```text
.
├── ansible/
│   └── hosts.cfg
├── templates/
│   └── hosts.tpl
├── main.tf
├── variables.tf
├── outputs.tf
├── provider.tf
├── terraform.tfvars
├── master
├── master.pub
├── .gitignore
└── README.md
```

---

# Customization

### Change Number of Worker Nodes

Update:

```hcl
server_count = 3
```

inside `variables.tf`.

---

### Change EC2 Instance Type

Example:

```hcl
instance_type = "t3.small"
```

---

### Update Inventory Template

Modify:

```
templates/hosts.tpl
```

to customize:

- Inventory groups
- Host variables
- Ansible variables

---

### Security Group

Update the inbound rules in `main.tf` to restrict SSH access as needed.

---

# Cleanup Resources

Destroy all AWS resources when they are no longer needed.

```bash
terraform destroy
```

---

# Notes

- `.terraform/` is excluded from Git.
- Terraform state files are excluded from Git.
- SSH private keys (`master`) should never be committed.
- For production environments, enable SSH host key checking instead of disabling it.

---

# License

This project is licensed under the **MIT License**.
