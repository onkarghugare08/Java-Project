variable "project" {
  description = "Short project name used in resource names"
  type        = string
  default     = "ngo"
}

variable "region" {
  description = "AWS region for the state bucket and the image repository"
  type        = string
  default     = "ap-south-1"
}
