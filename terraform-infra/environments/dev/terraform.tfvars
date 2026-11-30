# Example values for development environment
# Copy this file to terraform.tfvars and adjust values

region      = "ap-south-1"
environment = "dev"
project     = "goal-tracker"

# Network Configuration
vpc_cidr              = "10.0.0.0/16"
availability_zones    = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24"]
frontend_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
backend_subnet_cidrs  = ["10.0.21.0/24", "10.0.22.0/24"]
database_subnet_cidrs = ["10.0.31.0/24", "10.0.32.0/24"]
single_nat_gateway    = true # false for high availability (costs more)

# SSH Configuration
ssh_key_name     = "peer-key"
allowed_ssh_cidr = "103.196.29.7/32"

# Bastion Configuration
bastion_instance_type = "t3.micro"

# Frontend ASG Configuration
frontend_instance_type    = "t3.micro"
frontend_min_size         = 2
frontend_max_size         = 4
frontend_desired_capacity = 2

# Backend ASG Configuration
backend_instance_type    = "t3.micro"
backend_min_size         = 2
backend_max_size         = 6
backend_desired_capacity = 2

# RDS Configuration
db_instance_class      = "db.t3.micro"
db_allocated_storage   = 20
db_engine_version      = "17.7"
db_name                = "goalsdb"
db_username            = "postgres"
db_multi_az            = false # true for high availability
db_backup_retention    = 1
db_skip_final_snapshot = true # false for production

# Docker Hub Configuration
frontend_docker_image = "manoj03092005/goal-tracker-frontend:v1"
backend_docker_image  = "manoj03092005/goal-tracker-backend:v1"
dockerhub_username    = "manoj03092005"
dockerhub_password    = "" # Leave empty for public images, or use access token

# Tags
tags = {
  Environment = "dev"
  Project     = "goal-tracker"
  ManagedBy   = "terraform"
  Owner       = "devops-team"
}
