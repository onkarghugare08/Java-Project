output "function_name" {
  description = "Name of the backend Lambda function"
  value       = aws_lambda_function.backend.function_name
}

output "function_url" {
  description = "Lambda function URL (only usable with CloudFront's secret header)"
  value       = aws_lambda_function_url.backend.function_url
}

output "log_group" {
  description = "CloudWatch log group of the backend"
  value       = aws_cloudwatch_log_group.backend.name
}
