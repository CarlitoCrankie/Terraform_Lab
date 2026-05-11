resource "aws_iam_policy" "data_lake_access" {
  name        = "DataLakeBucketAccessPolicy"
  description = "Restrict S3 to data-lake buckets. Enforce AES256 encryption on upload."
  tags        = local.common_tags

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListDataLakeBucket"
        Effect   = "Allow"
        Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
        Resource = "arn:aws:s3:::${var.data_lake_bucket_prefix}-*"
      },
      {
        Sid      = "ReadWriteDataLakeObjects"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::${var.data_lake_bucket_prefix}-*/*"
      },
      {
        Sid      = "DenyUnencryptedUploads"
        Effect   = "Deny"
        Action   = "s3:PutObject"
        Resource = "arn:aws:s3:::${var.data_lake_bucket_prefix}-*/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "AES256"
          }
        }
      }
    ]
  })
}