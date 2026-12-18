output "address" {
  description = "Hostname of the database"
  value       = aws_db_instance.main.address
}

output "database_name" {
  description = "Name of the application database"
  value       = aws_db_instance.main.db_name
}

output "password" {
  description = "Master password"
  value       = random_password.master.result
  sensitive   = true
}

output "password_parameter" {
  description = "SSM parameter holding the master password"
  value       = aws_ssm_parameter.master_password.name
}

output "port" {
  description = "Port of the database"
  value       = aws_db_instance.main.port
}

output "username" {
  description = "Master user name"
  value       = aws_db_instance.main.username
}
