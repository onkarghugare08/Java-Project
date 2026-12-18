terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # State in the bootstrap bucket, with S3-native locking. Bucket and region come from
  # backend.hcl (made by scripts/aws-bootstrap.sh; not committed).
  backend "s3" {
    key          = "live/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
