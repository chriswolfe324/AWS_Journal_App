#------------------------------------------------------
#------------------------------------------------------
# Subnet Group

# telling the DB the IDs of the private subnets I created so it knows to  use them
resource "aws_db_subnet_group" "journal-db-subnets" {
  name       = "journal-db-subnets" #the name AWS will show
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
}


#------------------------------------------------------
#------------------------------------------------------
# Parameter Group

# settings for the RDS DB to use
resource "aws_db_parameter_group" "journal-postgres" {
  family = "postgres16" # matched to my version on proxmox
  name   = "journal-postgres"
  parameter {
    # refuse any unecrypted connection
    name  = "rds.force_ssl"
    value = "1"
  }
  parameter {
    # log queries that are slower than 1 sec so I can look into it
    name  = "log_min_duration_statement"
    value = "1000"
  }
}

#------------------------------------------------------
#------------------------------------------------------
# The DB server

resource "aws_db_instance" "journal-db" {
  identifier        = "journal-db"
  engine            = "postgres"
  engine_version    = "16"
  db_name           = "journal" # the name of the database my app will use
  instance_class    = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true
  multi_az          = false # no standby copy needed for demo

  username = "journal_admin"                 # admin account
  password = random_password.database.result # generated randomly from parameters.tf

  db_subnet_group_name   = aws_db_subnet_group.journal-db-subnets.name #from bl1 above
  vpc_security_group_ids = [aws_security_group.db.id]                  #from security.tf
  publicly_accessible    = false
  parameter_group_name   = aws_db_parameter_group.journal-postgres.name #from bl2 above

  backup_retention_period   = 7                     # keep 7 days
  backup_window             = "06:00-06:30"         #UTC time. 1am for me
  maintenance_window        = "sun:07:00-sun:08:00" #get to pick when AWS updates the RDS server
  deletion_protection       = true                  #cannot delete from anywhere
  skip_final_snapshot       = false
  final_snapshot_identifier = "journal-db-final"
}