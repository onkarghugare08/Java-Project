output "backend_function_name" {
  description = "Backend Lambda function name"
  value       = module.backend.function_name
}

output "backend_function_url" {
  description = "Lambda function URL (refuses requests that don't come through CloudFront)"
  value       = module.backend.function_url
}

output "backend_log_group" {
  description = "CloudWatch log group of the backend"
  value       = module.backend.log_group
}

output "database_address" {
  description = "Hostname of the PostgreSQL database (private)"
  value       = module.database.address
}

output "database_password_parameter" {
  description = "SSM parameter with the database master password"
  value       = module.database.password_parameter
}

output "distribution_id" {
  description = "CloudFront distribution ID"
  value       = module.edge.distribution_id
}

output "site_bucket" {
  description = "S3 bucket for the static site files"
  value       = module.edge.site_bucket
}

output "site_url" {
  description = "Public HTTPS address of the site"
  value       = module.edge.site_url
}
