# ── MAIN DATA LAKE BUCKET ─────────────────────────────────────────────────────

resource "aws_s3_bucket" "data_lake" {
  bucket = local.main_bucket_name

  # force_destroy = true for lab teardown
  force_destroy = true

  tags = local.common_tags
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ── LOGGING BUCKET ────────────────────────────────────────────────────────────

# Separate logging bucket
resource "aws_s3_bucket" "logs" {
  bucket        = local.logs_bucket_name
  force_destroy = true

  tags = merge(local.common_tags, {
    Purpose = "AuditLogs"
  })
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Logging bucket needs its own server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# ── FOLDER STRUCTURE ──────────────────────────────────────────────────────────

# Create folder structure (zero-byte objects)

resource "aws_s3_object" "folder_raw" {
  bucket  = aws_s3_bucket.data_lake.id
  key     = "raw/"
  content = ""
  server_side_encryption = "AES256"
}

resource "aws_s3_object" "folder_processed" {
  bucket                 = aws_s3_bucket.data_lake.id
  key                    = "processed/"
  content                = ""
  server_side_encryption = "AES256"
}

resource "aws_s3_object" "folder_curated" {
  bucket                 = aws_s3_bucket.data_lake.id
  key                    = "curated/"
  content                = ""
  server_side_encryption = "AES256"
}

resource "aws_s3_object" "folder_temp" {
  bucket                 = aws_s3_bucket.data_lake.id
  key                    = "temp/"
  content                = ""
  server_side_encryption = "AES256"
}

resource "aws_s3_object" "folder_archive" {
  bucket                 = aws_s3_bucket.data_lake.id
  key                    = "archive/"
  content                = ""
  server_side_encryption = "AES256"
}