output "ecr_repository_url" {
  description = "ECR repository URL for the backend image"
  value       = aws_ecr_repository.backend.repository_url
}

output "github_deploy_role_arn" {
  description = "Role GitHub Actions assumes to deploy"
  value       = aws_iam_role.github_deploy.arn
}

output "region" {
  description = "AWS region of the foundation resources"
  value       = var.region
}

output "state_bucket" {
  description = "S3 bucket that holds Terraform state"
  value       = aws_s3_bucket.state.bucket
}
