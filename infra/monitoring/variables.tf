variable "alert_email" {
  description = "Address that receives budget and alarm emails (set in terraform.tfvars, not committed)"
  type        = string
  sensitive   = true
}

variable "monthly_budget_usd" {
  description = "Monthly AWS budget for the whole account, in US dollars"
  type        = number
  default     = 20
}

variable "name" {
  description = "Name prefix of the live stack to watch"
  type        = string
  default     = "ngo-prod"
}

variable "project" {
  description = "Short project name used in tags"
  type        = string
  default     = "ngo"
}

variable "region" {
  description = "AWS region of the live stack"
  type        = string
  default     = "ap-south-1"
}
