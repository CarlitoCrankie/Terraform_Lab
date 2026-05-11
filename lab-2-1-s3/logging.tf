# ── S3 SERVER ACCESS LOGGING ──────────────────────────────────────────────────

# Records every S3 API call made against the main bucket:
# GetObject, PutObject, DeleteObject, ListBucket, etc.
resource "aws_s3_bucket_logging" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  target_bucket = aws_s3_bucket.logs.id
  target_prefix = "s3-access-logs/"
}

# ── CLOUDTRAIL ───────────────────────────────────────────────────────────────
resource "aws_s3_bucket_policy" "logs" {
  bucket     = aws_s3_bucket.logs.id
  depends_on = [aws_s3_bucket_public_access_block.logs]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [

      # Allow CloudTrail to check the bucket ACL (required by CloudTrail)
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = "arn:aws:s3:::${local.logs_bucket_name}"
      },

      # Allow CloudTrail to write log files to the bucket
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "arn:aws:s3:::${local.logs_bucket_name}/cloudtrail-logs/AWSLogs/${var.aws_account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

resource "aws_cloudtrail" "data_lake" {
  name                          = "${var.project_name}-audit-trail"
  s3_bucket_name                = aws_s3_bucket.logs.id
  s3_key_prefix                 = "cloudtrail-logs"
  include_global_service_events = true
  is_multi_region_trail         = false
  enable_logging                = true

  # Log S3 data events — records every GetObject, PutObject, DeleteObject
  # on the data lake bucket specifically.
  event_selector {
    read_write_type           = "All"
    include_management_events = true

    data_resource {
      type = "AWS::S3::Object"
      # The trailing /* captures all objects inside the bucket
      values = ["arn:aws:s3:::${local.main_bucket_name}/"]
    }
  }

  depends_on = [aws_s3_bucket_policy.logs]

  tags = local.common_tags
}