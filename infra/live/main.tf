data "aws_caller_identity" "current" {}

# Proves to the backend that a request came through CloudFront.
resource "random_password" "origin_secret" {
  length  = 48
  special = false
}

module "network" {
  source = "../modules/network"

  name = local.name
}

module "database" {
  source = "../modules/database"

  name              = local.name
  subnet_ids        = module.network.private_subnet_ids
  security_group_id = module.network.database_security_group_id
}

module "backend" {
  source = "../modules/backend"

  name                = local.name
  ecr_repository_name = "${var.project}-backend"
  image_tag           = var.image_tag
  subnet_ids          = module.network.private_subnet_ids
  security_group_id   = module.network.backend_security_group_id

  database_address  = module.database.address
  database_port     = module.database.port
  database_name     = module.database.database_name
  database_username = module.database.username
  database_password = module.database.password

  admin_email         = var.admin_email
  admin_password_hash = var.admin_password_hash
  origin_secret       = random_password.origin_secret.result
}

module "edge" {
  source = "../modules/edge"

  name                 = local.name
  account_id           = data.aws_caller_identity.current.account_id
  backend_function_url = module.backend.function_url
  origin_secret        = random_password.origin_secret.result
}
