terraform {
  # >= 1.5 for import blocks; S3 native locking (use_lockfile) needs >= 1.10.
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Bucket and region are passed at init time (-backend-config), never hard-coded.
  backend "s3" {
    key          = "infra/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

# Region comes from AWS_DEFAULT_REGION.
provider "aws" {
  default_tags {
    tags = {
      project = "novapay"
    }
  }
}
