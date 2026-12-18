variable "cidr_block" {
  description = "IPv4 range of the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "name" {
  description = "Prefix for resource names, e.g. ngo-prod"
  type        = string
}
