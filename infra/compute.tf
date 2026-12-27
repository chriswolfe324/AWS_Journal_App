# to find out who you're logged in as and get back your account no.
data "aws_caller_identity" "current" {}


# for holding releases of the app
resource "aws_s3_bucket" "app_bucket" {
  bucket = "journal-app-bucket-${data.aws_caller_identity.current.account_id}"
}



resource "aws_s3_bucket_public_access_block" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls = true

  ignore_public_acls = true

  # will not save any policy that would make the bucket public
  block_public_policy = true

  # if public policy DID get here, only my account and AWS services could use it   
  restrict_public_buckets = true
}



resource "aws_s3_bucket_server_side_encryption_configuration" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}



resource "aws_s3_bucket_lifecycle_configuration" "app_bucket" {
  bucket = aws_s3_bucket.app_bucket.id

  # rule to delete old versions of the app after 365 days
  # live version would get deleted too if not updated for 365 days
  rule {
    id     = "expire-old-app-versions"
    status = "Enabled"

    filter {
      prefix = "releases/"
    }

    expiration {
      days = 365
    }
  }
}