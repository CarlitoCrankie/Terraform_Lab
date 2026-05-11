# ── ENCRYPTION ────────────────────────────────────────────────────────────────

# Default encryption(AES256).
resource "aws_s3_bucket_server_side_encryption_configuration" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# ── VERSIONING ────────────────────────────────────────────────────────────────
resource "aws_s3_bucket_versioning" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ── BUCKET POLICY ─────────────────────────────────────────────────────────────
resource "aws_s3_bucket_policy" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id
  depends_on = [aws_s3_bucket_public_access_block.data_lake]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [

      # ── DENY 1: Block all non-HTTPS connections ──────────────────────────────
      {
        Sid       = "EnforceSSLOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          "arn:aws:s3:::${local.main_bucket_name}",
          "arn:aws:s3:::${local.main_bucket_name}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },

      # ── DENY 2: Block unencrypted uploads ────────────────────────────────────
      {
        Sid       = "DenyUnencryptedObjectUploads"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "arn:aws:s3:::${local.main_bucket_name}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "AES256"
          }
        }
      },

      # ── ALLOW 1: DataEngineerRole ─────────────────────────────────────────────
      {
        Sid    = "AllowDataEngineerRole"
        Effect = "Allow"
        Principal = {
          AWS = local.data_engineer_role_arn
        }
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.main_bucket_name}",
          "arn:aws:s3:::${local.main_bucket_name}/*"
        ]
      },

      # ── ALLOW 2: GlueServiceRole ──────────────────────────────────────────────
      {
        Sid    = "AllowGlueServiceRole"
        Effect = "Allow"
        Principal = {
          AWS = local.glue_service_role_arn
        }
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.main_bucket_name}",
          "arn:aws:s3:::${local.main_bucket_name}/*"
        ]
      },

      # ── ALLOW 3: RedshiftIAMRole ──────────────────────────────────────────────
      {
        Sid    = "AllowRedshiftRole"
        Effect = "Allow"
        Principal = {
          AWS = local.redshift_role_arn
        }
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${local.main_bucket_name}",
          "arn:aws:s3:::${local.main_bucket_name}/*"
        ]
      }
    ]
  })
}