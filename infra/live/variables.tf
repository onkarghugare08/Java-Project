variable "admin_email" {
  description = "Staff sign-in email"
  type        = string
}

variable "admin_password_hash" {
  description = "PBKDF2 hash of the staff password, made with ngo.Passwords (see README)"
  type        = string
  sensitive   = true

  validation {
    condition     = startswith(var.admin_password_hash, "pbkdf2$")
    error_message = "Use a hash made by ngo.Passwords (it starts with pbkdf2$), never a plain password."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}

variable "image_tag" {
  description = "Backend image tag in ECR to deploy (the git commit)"
  type        = string
}

variable "project" {
  description = "Short project name used in resource names"
  type        = string
  default     = "ngo"
}

variable "region" {
  description = "AWS region for Lambda and RDS"
  type        = string
  default     = "ap-south-1"
}
