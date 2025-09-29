output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_alb_dns_name" {
  description = "Public ALB DNS name"
  value       = module.public_alb.dns_name
}

output "private_alb_dns_name" {
  description = "Private ALB DNS name"
  value       = module.private_alb.dns_name
}

output "proxy_instance_ips" {
  description = "Proxy instance public IPs"
  value       = module.proxy_instances.public_ips
}

output "backend_instance_ips" {
  description = "Backend instance private IPs"
  value       = module.backend_instances.private_ips
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.s3.bucket_id
}