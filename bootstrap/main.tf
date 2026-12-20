# to find out who you're logged in as
data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "tf_state" {
  # passing in the account ID of who you're logged in as
  bucket = "journal-tfstate-${data.aws_caller_identity.current.account_id}"

  lifecycle {
    #terraform will not destroy this bucket
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  block_public_acls = true

  ignore_public_acls = true

  # will not save any policy that would make the bucket public
  block_public_policy = true

  # if public policy DID get here, only my account and AWS services could use it   
  restrict_public_buckets = true
}

# Deny everyone who is not using HTTPS
data "aws_iam_policy_document" "tf_state" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      aws_s3_bucket.tf_state.arn,        # the bucket
      "${aws_s3_bucket.tf_state.arn}/*", # the files inside the bucket
    ]

    condition {
      # Deny if the connection is not secure
      test     = "Bool"
      variable = "aws_SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id
  policy = data.aws_iam_policy_document.tf_state.json

  depends_on = [aws_s3_bucket_public_access_block.tf_state]

}