# PostgreSQL on RDS, private, encrypted. Tables are created by the backend (Flyway).

resource "random_password" "master" {
  length           = 32
  special          = true
  override_special = "!#%^*()-_=+[]{}<>:?" # RDS forbids / @ " and spaces
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.name}-db"
  subnet_ids = var.subnet_ids
}

#trivy:ignore:AWS-0133 Performance Insights is not needed at this size.
#trivy:ignore:AWS-0177 Deletion protection is off so the whole stack can be destroyed and rebuilt (see var.deletion_protection).
resource "aws_db_instance" "main" {
  identifier     = "${var.name}-db"
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = "ngo_system"
  username = "ngo_admin"
  password = random_password.master.result

  allocated_storage     = 20
  max_allocated_storage = 0 # no autoscaling: stay inside the free tier's 20 GB
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.security_group_id]
  publicly_accessible    = false
  multi_az               = false

  iam_database_authentication_enabled = true
  auto_minor_version_upgrade          = true
  apply_immediately                   = true
  backup_retention_period             = var.backup_retention_days
  copy_tags_to_snapshot               = true
  deletion_protection                 = var.deletion_protection
  skip_final_snapshot                 = !var.final_snapshot
  final_snapshot_identifier           = var.final_snapshot ? "${var.name}-db-final" : null
}

# For people (psql, troubleshooting). The backend gets the password as an encrypted
# Lambda environment variable instead: reading SSM from inside the private VPC would
# need a VPC endpoint (~$8/month).
resource "aws_ssm_parameter" "master_password" {
  name        = "/${var.name}/database/master-password"
  description = "Master password of the ${var.name} PostgreSQL database"
  type        = "SecureString"
  value       = random_password.master.result
}
