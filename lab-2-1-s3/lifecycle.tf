# ── LIFECYCLE POLICIES ────────────────────────────────────────────────────────

# Lifecycle policies automate cost optimisation.
# S3 Standard costs $0.023/GB — fine for active data.
# Glacier costs $0.004/GB — for data accessed rarely.
# Deep Archive costs $0.00099/GB — for compliance data never accessed.
# Automating these transitions saves 82%+ on storage costs over time.

resource "aws_s3_bucket_lifecycle_configuration" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  # Versioning must be enabled before lifecycle rules that
  # reference noncurrent versions can be applied.
  depends_on = [aws_s3_bucket_versioning.data_lake]

  # ── RULE 1: Archive processed data ─────────────────────────────────────────
  # processed/ holds cleaned, validated data.
  # After 90 days it is rarely accessed — move to Glacier.
  # After 180 days it is almost never accessed — move to Deep Archive.
  # This mirrors real company practice for compliance data.
  rule {
    id     = "archive-processed-data"
    status = "Enabled"

    filter {
      prefix = "processed/"
    }

    # Day 90: Move to Glacier Instant Retrieval
    # Still retrievable immediately but much cheaper
    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    # Day 180: Move to Deep Archive
    # Retrieval takes up to 12 hours — only for compliance/legal needs
    transition {
      days          = 180
      storage_class = "DEEP_ARCHIVE"
    }

    # Clean up old versions of processed files after 90 days
    # Without this, every overwritten file keeps all its old versions forever
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }

  # ── RULE 2: Delete temp data after 1 day ────────────────────────────────────
  # temp/ is for Spark job intermediate outputs and scratch space.
  # These files have zero value after the job completes.
  # Auto-deleting them keeps the bucket clean and costs near zero.
  rule {
    id     = "delete-temp-data"
    status = "Enabled"

    filter {
      prefix = "temp/"
    }

    # Expire (delete) objects 1 day after creation
    expiration {
      days = 1
    }

    # Also clean up any incomplete multipart uploads in temp/
    # These are partial uploads that never completed — pure waste
    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }

  # ── RULE 3: Long-term archive with GDPR deletion ────────────────────────────
  # archive/ holds data kept for legal/compliance reasons.
  # GDPR "right to be forgotten" requires deletion after retention period.
  # 7 years (2555 days) is the standard legal hold for financial data.
  rule {
    id     = "archive-and-delete-after-7-years"
    status = "Enabled"

    filter {
      prefix = "archive/"
    }

    # Day 1: Immediately move to Glacier — archive data is rarely accessed
    transition {
      days          = 1
      storage_class = "GLACIER_IR"
    }

    # Day 91: Move to Deep Archive (must be 90+ days after GLACIER_IR)
    transition {
      days          = 91
      storage_class = "DEEP_ARCHIVE"
    }

    # Day 2555 (7 years): Permanently delete — GDPR compliance
    expiration {
      days = 2555
    }
  }

  # ── RULE 4: Clean up old versions across entire bucket ───────────────────────
  # Versioning keeps every version of every object forever by default.
  # Without this rule, deleted or overwritten files accumulate indefinitely.
  # This rule caps version retention at 90 days for all folders
  # except archive (which has its own rule above).
  rule {
    id     = "clean-up-old-versions"
    status = "Enabled"

    filter {
      prefix = ""
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    # Remove delete markers left behind after all versions are gone
    expiration {
      expired_object_delete_marker = true
    }
  }
}