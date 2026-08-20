# holden:ignore:HLD_AWS_310: flow-log bucket with a 90-day expiration lifecycle — not a candidate for immutability, and Object Lock can only be set at creation (would require destroying/recreating a live bucket)
resource "aws_s3_bucket" "cloudhsm_v2_vpc_flow_logs" {
  bucket_prefix = "cloudhsm-v2-vpc-flow-logs-"
}

resource "aws_s3_bucket_public_access_block" "cloudhsm_v2_vpc_flow_logs" {
  bucket                  = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudhsm_v2_vpc_flow_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.cloudhsm_v2_vpc_flow_logs.arn
    }
  }
}

resource "aws_s3_bucket_versioning" "cloudhsm_v2_vpc_flow_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "cloudhsm_v2_vpc_flow_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id

  rule {
    id     = "expire-old-flow-logs"
    status = "Enabled"

    expiration {
      days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_logging" "cloudhsm_v2_vpc_flow_logs" {
  bucket        = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id
  target_bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_log_access_logs.id
  target_prefix = "flow-logs/"
}

resource "aws_flow_log" "cloudhsm_v2_vpc" {
  vpc_id               = aws_vpc.cloudhsm_v2_vpc.id
  traffic_type         = "ALL"
  log_destination_type = "s3"
  log_destination      = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.arn
}

data "aws_iam_policy_document" "cloudhsm_v2_vpc_flow_logs_bucket" {
  statement {
    sid    = "AWSLogDeliveryWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid    = "AWSLogDeliveryCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl", "s3:ListBucket"]
    resources = [aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.arn]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions   = ["s3:*"]
    resources = [aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.arn, "${aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.arn}/*"]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "cloudhsm_v2_vpc_flow_logs" {
  bucket = aws_s3_bucket.cloudhsm_v2_vpc_flow_logs.id
  policy = data.aws_iam_policy_document.cloudhsm_v2_vpc_flow_logs_bucket.json
}
