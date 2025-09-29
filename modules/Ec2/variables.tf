variable "instance_count" {
  description = "Number of instances to create"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "subnet_ids" {
  description = "List of subnet IDs"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for instances"
  type        = string
}

variable "key_name" {
  description = "AWS key pair name"
  type        = string
}

variable "instance_name" {
  description = "Name prefix for instances"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "install_apache" {
  description = "Whether to install Apache"
  type        = bool
  default     = false
}

variable "is_public" {
  description = "Whether instances are in public subnets"
  type        = bool
  default     = false
}
