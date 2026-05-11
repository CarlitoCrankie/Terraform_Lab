locals {
  # Common tags applied to every resource in this project
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  # Availability zones used in this lab
  az_1a = "${var.aws_region}a"
  az_1b = "${var.aws_region}b"
}