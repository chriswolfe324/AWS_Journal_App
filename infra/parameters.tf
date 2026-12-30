# generates a random password for my postgres DB
resource "random_password" "database" {
  length  = 32
  special = false # no special symbols

}

# for signing user session cookies
resource "random_password" "session_secret" {
  length  = 32
  special = false # no special symbols

}

# for storing the session_secret generated above in AWS parameter store
resource "aws_ssm_parameter" "session_secret" {

  # app looks for SESSION_SECRET in this folder
  name  = "/journal/prod/SESSION_SECRET"
  value = random_password.session_secret.result
  type  = "SecureString" # store encrypted

}

# for storing the 7 settings that don't have to be encrypted
resource "aws_ssm_parameter" "plain_settings" {
  for_each = {
    PORT           = "3000"
    NODE_ENV       = "production"
    TRUST_PROXY    = "2"
    MAIL_TRANSPORT = "ses"
    AWS_REGION     = "us-east-2"
    APP_URL        = "https://example.com"
    MAIL_FROM      = "noreply@example.com"
  }
  type  = "String"
  name  = "/journal/prod/${each.key}"
  value = each.value
}

# telling the app how to find the DB, the name, and how to log in
resource "aws_ssm_parameter" "db_url" {
  name  = "/journal/prod/DATABASE_URL"
  type  = "SecureString" # store encrypted
  value = "postgres://${aws_db_instance.journal-db.username}:${random_password.database.result}@${aws_db_instance.journal-db.address}:5432/${aws_db_instance.journal-db.db_name}?sslmode=require"
}
