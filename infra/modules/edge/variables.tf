variable "account_id" {
  description = "AWS account ID, to make the bucket name unique"
  type        = string
}

variable "backend_function_url" {
  description = "Lambda function URL of the backend"
  type        = string
}

variable "name" {
  description = "Prefix for resource names, e.g. ngo-prod"
  type        = string
}

variable "origin_secret" {
  description = "Secret header value CloudFront sends to the backend"
  type        = string
  sensitive   = true
}
