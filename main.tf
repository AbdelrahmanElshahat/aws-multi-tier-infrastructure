# VPC Module
module "vpc" {
  source = "./modules/vpc"
  
  vpc_cidr = var.vpc_cidr
  public_subnets = var.public_subnets
  private_subnets = var.private_subnets
  availability_zones = var.availability_zones
  environment = var.environment
  project_name = var.project_name
}

# S3 Bucket for state and logs
module "s3" {
  source = "./modules/s3"
  
  bucket_name = "${var.project_name}-${var.environment}-logs"
  environment = var.environment
}

# Public ALB
module "public_alb" {
  source = "./modules/ALB"
  
  name = "${var.project_name}-public-alb"
  internal = false
  subnets = module.vpc.public_subnet_ids
  security_groups = [module.vpc.public_alb_sg_id]
  vpc_id = module.vpc.vpc_id
  target_instances = module.proxy_instances.instance_ids
  environment = var.environment
}

# Private ALB
module "private_alb" {
  source = "./modules/ALB"
  
  name = "${var.project_name}-private-alb"
  internal = true
  subnets = module.vpc.private_subnet_ids
  security_groups = [module.vpc.private_alb_sg_id]
  vpc_id = module.vpc.vpc_id
  target_instances = module.backend_instances.instance_ids
  environment = var.environment
}

# Proxy Instances (Public)
module "proxy_instances" {
  source = "./modules/Ec2"
  
  instance_count = 2
  instance_type = var.instance_type
  subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.vpc.proxy_sg_id
  key_name = aws_key_pair.main.key_name
  instance_name = "proxy"
  environment = var.environment
  install_apache = true
  is_public = true
}

# Backend Instances (Private)
module "backend_instances" {
  source = "./modules/Ec2"
  
  instance_count = 2
  instance_type = var.instance_type
  subnet_ids = module.vpc.private_subnet_ids
  security_group_id = module.vpc.backend_sg_id
  key_name = aws_key_pair.main.key_name
  instance_name = "backend"
  environment = var.environment
  install_apache = true
  is_public = false
}

# Generate Ansible inventory
resource "local_file" "ansible_inventory" {
  depends_on = [module.proxy_instances, module.backend_instances]
  
  content = templatefile("${path.module}/ansible/inventory.tpl", {
    proxy_ips = module.proxy_instances.public_ips
    backend_ips = module.backend_instances.private_ips
  })
  
  filename = "${path.module}/ansible/inventory"
}

# Local exec to write IPs to file
resource "local_file" "all_ips" {
  depends_on = [module.proxy_instances, module.backend_instances]
  
  content = templatefile("${path.module}/templates/ips.tpl", {
    proxy_ips = module.proxy_instances.public_ips
    backend_ips = module.backend_instances.private_ips
  })
  
  filename = "${path.module}/all-ips.txt"
}

# Run Ansible playbook
resource "null_resource" "ansible_playbook" {
  depends_on = [local_file.ansible_inventory, aws_key_pair.main]
  
  provisioner "local-exec" {
    command = "cd ansible && sleep 30 && ansible-playbook -i inventory playbook.yml || true"
  }
}
