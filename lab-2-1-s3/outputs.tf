# ── MAIN BUCKET ───────────────────────────────────────────────────────────────
output "main_bucket_name" {
  description = "Name of the main data lake bucket"
  value       = aws_s3_bucket.data_lake.id
}

output "main_bucket_arn" {
  description = "ARN of the main data lake bucket"
  value       = aws_s3_bucket.data_lake.arn
}

output "main_bucket_domain" {
  description = "Regional domain name of the main bucket"
  value       = aws_s3_bucket.data_lake.bucket_regional_domain_name
}

# ── LOGGING BUCKET ────────────────────────────────────────────────────────────
output "logs_bucket_name" {
  description = "Name of the audit logs bucket"
  value       = aws_s3_bucket.logs.id
}

output "logs_bucket_arn" {
  description = "ARN of the audit logs bucket"
  value       = aws_s3_bucket.logs.arn
}

# ── FOLDER PATHS ──────────────────────────────────────────────────────────────
output "raw_prefix" {
  description = "S3 URI for the raw zone — use in Glue jobs and ingestion pipelines"
  value       = "s3://${aws_s3_bucket.data_lake.id}/raw/"
}

output "processed_prefix" {
  description = "S3 URI for the processed zone"
  value       = "s3://${aws_s3_bucket.data_lake.id}/processed/"
}

output "curated_prefix" {
  description = "S3 URI for the curated zone"
  value       = "s3://${aws_s3_bucket.data_lake.id}/curated/"
}

output "temp_prefix" {
  description = "S3 URI for the temp zone"
  value       = "s3://${aws_s3_bucket.data_lake.id}/temp/"
}

output "archive_prefix" {
  description = "S3 URI for the archive zone"
  value       = "s3://${aws_s3_bucket.data_lake.id}/archive/"
}

# ── CLOUDTRAIL ────────────────────────────────────────────────────────────────
output "cloudtrail_name" {
  description = "Name of the CloudTrail audit trail"
  value       = aws_cloudtrail.data_lake.name
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail audit trail"
  value       = aws_cloudtrail.data_lake.arn
}

# ── SUMMARY ───────────────────────────────────────────────────────────────────
# Single output that gives a full picture — useful for documentation
output "data_lake_summary" {
  description = "Complete summary of the data lake configuration"
  value = {
    main_bucket    = aws_s3_bucket.data_lake.id
    logs_bucket    = aws_s3_bucket.logs.id
    cloudtrail     = aws_cloudtrail.data_lake.name
    encryption     = "SSE-S3 (AES256)"
    versioning     = "Enabled"
    zones          = ["raw", "processed", "curated", "temp", "archive"]
    region         = var.aws_region
  }
}