output "distribution_id" {
  description = "CloudFront distribution ID (for cache invalidation)"
  value       = aws_cloudfront_distribution.main.id
}

output "site_bucket" {
  description = "S3 bucket for the static site files"
  value       = aws_s3_bucket.site.bucket
}

output "site_url" {
  description = "Public HTTPS address of the site"
  value       = "https://${aws_cloudfront_distribution.main.domain_name}"
}
