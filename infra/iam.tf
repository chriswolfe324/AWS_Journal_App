#------------------------------------------------------
#------------------------------------------------------
#Data Blocks

# Who may use the IAM role
data "aws_iam_policy_document" "trust_policy" {
  statement {
    actions = ["sts:AssumeRole"] #Security Token Service: Assume role
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"] # Ec2 is allowed to assume the IAM role
    }
  }
}


# What the IAM role is allowed to do
data "aws_iam_policy_document" "permissions" {

  # read the app's settings
  statement {
    sid     = "ReadParameters"
    actions = ["ssm:GetParametersByPath"]
    # what resources it may perform the action on
    resources = ["arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:parameter/journal/*"]
  }

  # decrypt and read DB password
  statement {
    sid     = "DecryptParameters"
    actions = ["kms:Decrypt"]
    #which key can be used
    resources = [data.aws_kms_alias.ssm.target_key_arn]
  }

  #Download the journal app from the S3 bucket
  statement {
    sid       = "ReadReleases"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.app_bucket.arn}/releases/*"]
  }

  statement {
    sid = "AssociateEipAndSendEmail"
    actions = [
      "ec2:AssociateAddress", # associate elastic IP address
      "ses:SendEmail",        # lets app send the email it needs to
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

# find the address for the kms key you're using. Block 2 Rule 2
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


#AWS Managed Policy
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


#AWS Managed Policy
resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}


resource "aws_iam_role_policy" "app_permissions" {
  name   = "app_permissions"
  role   = aws_iam_role.app_role.id
  policy = data.aws_iam_policy_document.permissions.json
}

# IAM role attaches to the instance profile
resource "aws_iam_instance_profile" "app_profile" {
  name = "app_profile"
  role = aws_iam_role.app_role.name
}

#------------------------------------------------------
#------------------------------------------------------