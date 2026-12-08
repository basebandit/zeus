# Credentials come from the caller: the GitHub Actions role in CI, the zeus-shared SSO profile locally.
provider "aws" {
  region              = local.region
  allowed_account_ids = [var.shared_services_account_id]
}

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.49"
    }
  }
}
