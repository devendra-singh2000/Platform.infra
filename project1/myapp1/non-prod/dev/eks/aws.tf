terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "app-services/eks/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

data "terraform_remote_state" "vpc" {
  backend   = "s3"
  workspace = terraform.workspace

  config = {
    bucket  = "generic-terraform"
    key     = "network-services/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
