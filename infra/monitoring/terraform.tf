terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Same bucket as the live stack (backend.hcl, not committed), separate state.
  backend "s3" {
    key          = "monitoring/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
