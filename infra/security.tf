# Cloudfront 

data "aws_ec2_managed_prefix_list" "cloudfront" {
  #get the list of IP addresses cloudfront uses
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# block for letting cloudfront into my app server on port 80
resource "aws_vpc_security_group_ingress_rule" "app_80_cloudfront" {
  #the ingress rule for cloudfront is on app server
  security_group_id = aws_security_group.app.id

  #only IP addresses on the above list may enter
  prefix_list_id = data.aws_ec2_managed_prefix_list.cloudfront.id

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
}

#---------------------------------------------------------------------------
#---------------------------------------------------------------------------
# App Server's Security Group

resource "aws_security_group" "app" {
  name = "app_sg"
  # what this security group allows
  description = "Allow 80 in from cloudfront, 443 out to anywhere, and 5432 out to DB SG"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "app_sg"
  }
}

# app server can go out anywhere on port 443
resource "aws_vpc_security_group_egress_rule" "app_443_ipv4" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# app can talk to Postgres DB on port 5432
resource "aws_vpc_security_group_egress_rule" "app_5432_db" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}


#---------------------------------------------------------------------------
#---------------------------------------------------------------------------
# DB Server's Security Group

resource "aws_security_group" "db" {
  name = "db_sg"
  # what this SG allows
  description = "Allow in 5432 from the app sg"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "db_sg"
  }
}

# only the app server can talk to the DB
resource "aws_vpc_security_group_ingress_rule" "db_5432_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}