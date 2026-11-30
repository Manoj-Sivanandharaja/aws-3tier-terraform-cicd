# Goal Tracker - 3-Tier AWS Infrastructure

Highly available 3-tier application: Node.js frontend, Go backend, PostgreSQL database.

## Quick Deployment

### 1. Build and Push Docker Images

```bash
# Login to Docker Hub
docker login

# Build and push frontend
cd frontend
docker build -t YOUR_USERNAME/goal-tracker-frontend:latest .
docker push YOUR_USERNAME/goal-tracker-frontend:latest

# Build and push backend
cd ../backend
docker build -t YOUR_USERNAME/goal-tracker-backend:latest .
docker push YOUR_USERNAME/goal-tracker-backend:latest
```

### 2. Configure Terraform

```bash
cd terraform-infra/environments/dev
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

**Required Configuration:**
```hcl
region      = "us-east-1"
environment = "dev"
project     = "goal-tracker"

ssh_key_name     = "YOUR_KEY_NAME"
allowed_ssh_cidr = "YOUR_IP/32"

frontend_docker_image = "YOUR_USERNAME/goal-tracker-frontend:latest"
backend_docker_image  = "YOUR_USERNAME/goal-tracker-backend:latest"
dockerhub_username    = "" # Leave empty for public Docker Hub images
# Never store passwords or tokens in .tfvars, Terraform state, or Git.
# For private registries or sensitive inputs, pass TF_VAR_* via GitHub Actions Secrets
# or fetch credentials at runtime from AWS Secrets Manager.

# High Availability (optional)
single_nat_gateway = false  # true = cost optimized, false = HA
db_multi_az        = true   # true = HA, false = cost optimized
```

### 3. Deploy Infrastructure

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

**Deployment Time:** ~15-20 minutes

### 4. Access Application

```bash
# Get application URL
terraform output application_url

# Get bastion IP for SSH access
terraform output bastion_public_ip
```

## Architecture

**Deployed Resources:**
- VPC with 8 subnets across 2 AZs (public, frontend, backend, database)
- Public ALB for internet traffic
- Internal ALB for backend communication
- Auto Scaling Groups (Frontend: 2-4, Backend: 2-6 instances)
- RDS PostgreSQL (Multi-AZ optional)
- NAT Gateway (1 or 2 for HA)
- Bastion host for SSH access
- Secrets Manager for credentials
- CloudWatch for logging

## Update Application

```bash
# Rebuild and push images
docker build -t YOUR_USERNAME/goal-tracker-frontend:latest ./frontend
docker push YOUR_USERNAME/goal-tracker-frontend:latest

# Trigger instance refresh
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name dev-goal-tracker-frontend-asg \
  --region us-east-1
```

## Troubleshooting

**Check logs:**
```bash
aws logs tail /aws/ec2/dev-goal-tracker/frontend --follow --region us-east-1
```

**SSH to instances via bastion:**
```bash
ssh -i your-key.pem ec2-user@BASTION_IP
ssh ec2-user@PRIVATE_INSTANCE_IP
```

**View container status:**
```bash
docker ps -a
docker logs goal-tracker-frontend
```

## Cleanup

```bash
terraform destroy -auto-approve
```

## Local Development

```bash
cd docker-local-deployment
docker-compose up -d
```

Access at: http://localhost:3000

---

**Stack:** Terraform | Docker | AWS | Node.js | Go | PostgreSQL

## End-to-End CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/terraform-cicd.yml`) automates validation, security scanning, container packaging, infrastructure deployment, and post-deploy verification across **Pull Requests** and **`main` branch pushes**:

| Stage | Trigger | Execution Details |
| :--- | :--- | :--- |
| **1. Application Validation & Tests** | PR & `main` | Runs `go vet` / `go test` on the Go backend and dependency/test checks on the Node.js frontend. |
| **2. Docker Image Build** | PR & `main` | Builds multi-stage images for `goal-tracker-frontend` and `goal-tracker-backend` tagged with the Git commit SHA (`${{ github.sha }}`). |
| **3. Vulnerability Scanning (IaC & Images)** | PR & `main` | Runs **Aqua Trivy** (`trivy image` and `trivy config`) plus **TFLint** to detect container CVEs and Terraform security misconfigurations. |
| **4. Image Publishing** | `main` only | Authenticates to Docker Hub via encrypted GitHub Secrets (`DOCKERHUB_USERNAME` / `DOCKERHUB_TOKEN`) and pushes SHA + `latest` tags (skipped on PRs). |
| **5. Terraform Format, Validate & Plan** | PR & `main` | Enforces `terraform fmt -check`, validates modules, generates a deterministic `tfplan` artifact, and pauses at the **`prod` environment approval gate**. |
| **6. AWS OIDC Deployment** | `main` (Approved) | Assumes `github-actions-terraform-3tier-role` via GitHub OIDC (short-lived STS tokens, zero static AWS keys) and executes `terraform apply`. |
| **7. Live Health Verification** | `main` (Post-Apply) | Queries the Public ALB DNS endpoint and polls `/` and `/api/goals` until both return HTTP `200`, verifying Frontend → Internal ALB → Backend → RDS connectivity. |
| **8. Automated Teardown** | Manual (`workflow_dispatch`) | Dedicated `.github/workflows/terraform-destroy.yml` workflow requires explicit confirmation and `prod` approval to cleanly destroy all 67 AWS resources. |

## Deployment & Verification

### 1. Automated CI/CD Pipeline & Manual Approval Gate
![GitHub Actions CI/CD](docs/images/cicd-pipeline.png)

### 2. Multi-AZ VPC Network Topology (8 Subnets, IGW & NAT Gateway)
![VPC Resource Map](docs/images/vpc-resource-map.png)

### 3. Auto Scaling EC2 Fleet & RDS PostgreSQL Database
![EC2 Instances](docs/images/ec2-instances.png)
![RDS PostgreSQL](docs/images/rds-postgres.png)

### 4. End-to-End Live Application (Public ALB → Internal ALB → RDS)
![Live Goal Tracker App](docs/images/live-app.png)

### 5. Automated Infrastructure Teardown (Cost Control)
![Terraform Destroy](docs/images/cicd-destroy.png)
