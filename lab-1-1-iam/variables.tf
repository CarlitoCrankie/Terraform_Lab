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

variable "data_lake_bucket_prefix" {
  description = "S3 bucket name prefix for the data lake policy"
  type        = string
  default     = "data-lake"
}