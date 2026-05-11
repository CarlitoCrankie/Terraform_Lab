variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "Your AWS account ID — used to construct globally unique bucket names and role ARNs"
  type        = string
}

variable "project_name" {
  description = "Project identifier used in naming and tagging"
  type        = string
  default     = "data-platform"
}

variable "environment" {
  description = "Deployment environment: dev, staging, or production"
  type        = string
  default     = "production"
}

variable "cost_center" {
  description = "Cost center tag value for billing tracking"
  type        = string
  default     = "Analytics"
}

variable "owner" {
  description = "Team that owns these resources"
  type        = string
  default     = "DataEngineering"
}