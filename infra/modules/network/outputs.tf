output "backend_security_group_id" {
  description = "Security group for the backend Lambda"
  value       = aws_security_group.backend.id
}

output "database_security_group_id" {
  description = "Security group for the database"
  value       = aws_security_group.database.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs, one per availability zone"
  value       = [for subnet in aws_subnet.private : subnet.id]
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}
