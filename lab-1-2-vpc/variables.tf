variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project identifier used in naming and tagging"
  type        = string
  default     = "data-platform"
}

variable "environment" {
  description = "Deployment environment: dev, staging, or production"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_1a_cidr" {
  description = "CIDR block for private subnet in us-east-1a (databases)"
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_1b_cidr" {
  description = "CIDR block for private subnet in us-east-1b (applications)"
  type        = string
  default     = "10.0.3.0/24"
}

variable "create_nat_gateway" {
  description = "Whether to create the NAT Gateway and Elastic IP. Set to false to destroy them and save $0.32/hour when not needed."
  type        = bool
  default     = true
}