#------------------------------------------------------
#------------------------------------------------------
#Data Blocks

data "aws_iam_policy_document" "trust_policy" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}


data "aws_iam_policy_document" "permissions" {
  statement {
    sid       = "ReadParameters"
    actions   = ["ssm:GetParametersByPath"]
    resources = ["arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:parameter/journal/*"]
  }
  statement {
    sid       = "DecryptParameters"
    actions   = ["kms:Decrypt"]
    resources = [data.aws_kms_alias.ssm.target_key_arn]
  }
  statement {
    sid       = "ReadReleases"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.app_bucket.arn}/releases/*"]
  }
  statement {
    sid = "AssociateEipAndSendEmail"
    actions = [
      "ec2:AssociateAddress",
      "ses:SendEmail",
      "ses:SendRawEmail",
    ]
    resources = ["*"]
  }
}


output "account_id" {
  value = data.aws_caller_identity.current.account_id
}


# this data block is for the region we're building in
data "aws_region" "current" {}


data "aws_kms_alias" "ssm" {
  name = "alias/aws/ssm"
}


#------------------------------------------------------
#------------------------------------------------------
#Resource Blocks

resource "aws_iam_role" "app_role" {
  name               = "app_role"
  assume_role_policy = data.aws_iam_policy_document.trust_policy.json
}


resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}


resource "aws_iam_role_policy" "app_permissions" {
  name   = "app_permissions"
  role   = aws_iam_role.app_role.id
  policy = data.aws_iam_policy_document.permissions.json
}


resource "aws_iam_instance_profile" "app_profile" {
  name = "app_profile"
  role = aws_iam_role.app_role.name
}

#------------------------------------------------------
#------------------------------------------------------