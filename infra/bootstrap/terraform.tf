terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # First run uses local state; scripts/aws-bootstrap.sh then moves it into the
  # bucket this stack creates. Settings come from backend.hcl (made by the script); without
  # this block Terraform ignores backend.hcl and silently keeps using local state.
  backend "s3" {}
}
