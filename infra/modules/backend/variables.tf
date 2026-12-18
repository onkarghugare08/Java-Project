variable "admin_email" {
  description = "Staff sign-in email"
  type        = string
}

variable "admin_password_hash" {
  description = "PBKDF2 hash of the staff password (made with ngo.Passwords)"
  type        = string
  sensitive   = true
}

variable "database_address" {
  description = "Hostname of the database"
  type        = string
}

variable "database_name" {
  description = "Name of the application database"
  type        = string
}

variable "database_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "database_port" {
  description = "Port of the database"
  type        = number
}

variable "database_username" {
  description = "Database user name"
  type        = string
}

variable "ecr_repository_name" {
  description = "ECR repository holding the backend image"
  type        = string
}

variable "image_tag" {
  description = "Tag of the backend image to run (the git commit)"
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep the backend's logs"
  type        = number
  default     = 14
}

variable "memory_mb" {
  description = "Lambda memory; CPU grows with it (1769 MB = one full vCPU)"
  type        = number
  default     = 2048
}

variable "name" {
  description = "Prefix for resource names, e.g. ngo-prod"
  type        = string
}

variable "origin_secret" {
  description = "Secret header value that proves a request came through CloudFront"
  type        = string
  sensitive   = true
}

variable "security_group_id" {
  description = "Security group for the Lambda function"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the Lambda function"
  type        = list(string)
}
