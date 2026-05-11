locals {
  # ── Bucket names ────────────────────────────────────────────────────────────
  # S3 bucket names must be globally unique worldwide.
  # Including the account ID guarantees uniqueness since no two
  # AWS accounts share the same ID.
  main_bucket_name = "data-lake-prod-${var.aws_account_id}"
  logs_bucket_name = "data-lake-prod-logs-${var.aws_account_id}"

  # ── Role ARNs from Lab 1.1 ───────────────────────────────────────────────────
  # These are constructed from the account ID rather than hard-coded.
  # If you ever move to a different account, only terraform.tfvars changes.
  data_engineer_role_arn = "arn:aws:iam::${var.aws_account_id}:role/DataEngineerRole"
  glue_service_role_arn  = "arn:aws:iam::${var.aws_account_id}:role/GlueServiceRole"
  redshift_role_arn      = "arn:aws:iam::${var.aws_account_id}:role/RedshiftIAMRole"

  # ── Common tags ──────────────────────────────────────────────────────────────
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
    CostCenter  = var.cost_center
    Purpose     = "DataLake"
    ManagedBy   = "terraform"
  }
}