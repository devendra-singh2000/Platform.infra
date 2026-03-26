terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "shared-services/sns/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
