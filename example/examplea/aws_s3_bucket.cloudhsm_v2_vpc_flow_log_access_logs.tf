# holden:ignore:HLD_AWS_144: dedicated access-logs bucket for the flow-log bucket; a third bucket to log the logging bucket is not warranted for this example
# holden:ignore:HLD_AWS_310: access-logs bucket with a 90-day expiration lifecycle — not a candidate for immutability, and Object Lock can only be set at creation (would require destroying/recreating a live bucket)
resource "aws_s3_bucket" "cloudhsm_v2_vpc_flow_log_access_logs" {
  bucket_prefix = "cloudhsm-v2-vpc-flow-log-access-logs-"
}

resource "aws_s3_bucket_public_access_block" "cloudhsm_v2_vpc_flow_log_access_logs" {
  bucket                  = aws_s3_bucket.cloudhsm_v2_vpc_flow_log_access_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# holden:ignore:HLD_AWS_282: S3 access-logs target bucket — server access logging doesn't support SSE-KMS on the destination, only SSE-S3 (AES256)
resource "aws_s3_bucket_server_side_encryption_configuration" "cloudhsm_v2_vpc_flow_log_access_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_log_access_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "cloudhsm_v2_vpc_flow_log_access_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_log_access_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "cloudhsm_v2_vpc_flow_log_access_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_log_access_logs.id

  rule {
    id     = "expire-old-access-logs"
    status = "Enabled"

    expiration {
      days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
