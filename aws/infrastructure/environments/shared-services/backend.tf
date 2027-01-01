terraform {
  # bucket is passed at init: -backend-config="bucket=<state bucket>"
  backend "s3" {
    key          = "shared-services/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
