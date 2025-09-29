output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "public_alb_sg_id" {
  description = "Public ALB security group ID"
  value       = aws_security_group.public_alb_sg.id
}

output "private_alb_sg_id" {
  description = "Private ALB security group ID"
  value       = aws_security_group.private_alb_sg.id
}

output "proxy_sg_id" {
  description = "Proxy security group ID"
  value       = aws_security_group.proxy_sg.id
}

output "backend_sg_id" {
  description = "Backend security group ID"
  value       = aws_security_group.backend_sg.id
}
