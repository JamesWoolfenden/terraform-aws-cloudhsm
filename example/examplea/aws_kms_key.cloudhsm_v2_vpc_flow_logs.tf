data "aws_caller_identity" "current" {}

# holden:ignore:HLD_AWS_222: resources = ["*"] in a KMS key resource-based policy means "this key", not account-wide — standard AWS convention for key policies
data "aws_iam_policy_document" "cloudhsm_v2_vpc_flow_logs_kms" {
  statement {
    sid    = "EnableRootAccountAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowFlowLogsDeliveryKeyUsage"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }

    actions   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_kms_key" "cloudhsm_v2_vpc_flow_logs" {
  description             = "Encrypts the CloudHSM example VPC flow-log S3 buckets"
  enable_key_rotation     = true
  deletion_window_in_days = 7
  policy                  = data.aws_iam_policy_document.cloudhsm_v2_vpc_flow_logs_kms.json

  lifecycle {
    prevent_destroy = true
  }
}
