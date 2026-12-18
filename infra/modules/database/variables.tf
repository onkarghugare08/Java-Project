variable "backup_retention_days" {
  description = "Days of automated backups (AWS free plan accounts may allow at most 1)"
  type        = number
  default     = 1
}

variable "deletion_protection" {
  description = "Stop the database from being deleted"
  type        = bool
  default     = false
}

variable "engine_version" {
  description = "PostgreSQL major version; minor upgrades are automatic"
  type        = string
  default     = "17"
}

variable "final_snapshot" {
  description = "Take a snapshot when the database is destroyed"
  type        = bool
  default     = false
}

variable "instance_class" {
  description = "RDS instance size"
  type        = string
  default     = "db.t4g.micro"
}

variable "name" {
  description = "Prefix for resource names, e.g. ngo-prod"
  type        = string
}

variable "security_group_id" {
  description = "Security group that allows PostgreSQL from the backend"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the database (two availability zones)"
  type        = list(string)
}
