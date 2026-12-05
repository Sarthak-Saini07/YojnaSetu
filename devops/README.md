# YojnaSetu — Beginner-Friendly AWS DevOps Pipeline

This directory implements a clean, modular Infrastructure-as-Code, Configuration Management, Compliance, and Monitoring pipeline for **YojnaSetu** on **AWS Free Tier** (`ap-south-1`, `t2.micro`, Ubuntu 24.04 LTS).

---

## Tool Roles (Viva Quick Summary)

| Tool | Responsibility | Target Host |
| :--- | :--- | :--- |
| **Terraform** | Provisions AWS Security Group & 2 `t2.micro` EC2 instances | AWS Cloud (`ap-south-1`) |
| **Ansible** | Automates OS setup, 1GB swapfile, app deployment (PM2 + Nginx), and Nagios setup | `[app]` & `[ops]` |
| **Puppet** | Enforces system compliance (`nginx`, `ufw`, `/etc/motd` banner) | `YojnaSetu-App-Server` |
| **Nagios 4** | Monitors host reachability (`PING`), HTTP port 80, and `/health` API | `YojnaSetu-Ops-Server` |

---

## Directory Structure

```text
devops/
├── terraform/
│   ├── main.tf          # Provider, Ubuntu 24.04 AMI, Security Group, 2 EC2 instances
│   ├── variables.tf     # Region (ap-south-1), instance type (t2.micro), key pair name
│   └── outputs.tf       # Public IP outputs for App and Ops servers
├── ansible/
│   ├── inventory.ini    # [app] and [ops] hosts + SSH key path
│   └── playbook.yml     # Sequential deployment & configuration tasks
├── puppet/
│   └── site.pp          # Standalone Puppet compliance manifest
├── nagios/
│   └── yojnasetu.cfg    # Nagios host + PING, HTTP Port 80, and /health checks
└── README.md            # This guide
```

---

## Step-by-Step Deployment Commands

### 1. Provision Infrastructure with Terraform

Make sure AWS credentials (`aws configure`) and an existing EC2 key pair in `ap-south-1` are ready.

```bash
cd devops/terraform
terraform init
terraform apply -var="key_name=YOUR_AWS_KEYPAIR_NAME"
```

After `terraform apply` completes, note the printed public IPs (or run `terraform output`):

```bash
terraform output
# app_server_public_ip = "13.233.xx.xx"
# ops_server_public_ip = "15.206.xx.xx"
```

---

### 2. Populate Inventory and Nagios Config

1. Copy the sanitized inventory template and replace the placeholders:

```bash
cd devops/ansible
cp inventory.example.ini inventory.ini
```

Edit `devops/ansible/inventory.ini` with your Terraform output IPs:

```ini
[app]
<APP_SERVER_IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/your-key.pem

[ops]
<OPS_SERVER_IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/your-key.pem

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/your-key.pem
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

2. Edit `devops/nagios/yojnasetu.cfg` and replace `<APP_SERVER_PUBLIC_IP>` with the App Server's public IP.

3. Ensure your `.pem` key has strict SSH permissions:

```bash
chmod 400 ~/.ssh/your-key.pem
```

---

### 3. Run the Ansible Playbook

```bash
cd devops/ansible
ansible-playbook -i inventory.ini playbook.yml
```

> **Note:** On the App server, if your deployment connects to MongoDB Atlas, place your `.env` file in `/home/ubuntu/YojnaSetu/backend/.env` and restart the PM2 process (`pm2 restart yojnasetu-backend`).

Verify the app health endpoint:

```bash
curl http://<APP_SERVER_PUBLIC_IP>/health
```

Expected response (`200 OK`):

```json
{
  "status": "ok",
  "uptime": 12.45,
  "service": "Government Scheme Recommendation System API",
  "environment": "development",
  "database": {
    "status": "connected",
    "database_name": "government_scheme_db",
    "error": null
  }
}
```

---

### 4. Set the Nagios Web Password (`nagiosadmin`)

SSH into the **Ops Server** (`YojnaSetu-Ops-Server`) and create the `nagiosadmin` password using `htdigest`:

```bash
ssh -i ~/.ssh/your-key.pem ubuntu@<OPS_SERVER_PUBLIC_IP>
sudo htdigest -c /etc/nagios4/htdigest.users Nagios4 nagiosadmin
sudo systemctl restart nagios4 apache2
```

Open the Nagios Dashboard in your browser:

- **Nagios UI**: `http://<OPS_SERVER_PUBLIC_IP>/nagios4`
- **Username**: `nagiosadmin`
- **Password**: *(the password you set above)*

Under **Services**, you will see `YojnaSetu-App-Server` monitored for **PING**, **HTTP Port 80**, and **Health API Check (`/health`)**.

---

### 5. Tear Down Infrastructure (`terraform destroy`)

To avoid any AWS charges once your demo/viva is finished, destroy all created resources:

```bash
cd devops/terraform
terraform destroy -var="key_name=YOUR_AWS_KEYPAIR_NAME"
```

