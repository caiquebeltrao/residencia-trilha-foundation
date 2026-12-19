terraform {
  # 1.10+ é necessário para o lock nativo do backend S3 (use_lockfile).
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

provider "aws" {
  region              = "us-east-1"
  profile             = "residencia-terraform-backend"
  allowed_account_ids = ["196910872592"]

  default_tags {
    tags = {
      Project   = "residencia-foundation"
      Stack     = "02-backend-stack"
      Sprint    = "06"
      ManagedBy = "terraform"
    }
  }
}
