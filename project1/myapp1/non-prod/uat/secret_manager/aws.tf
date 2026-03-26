terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "app-services/secret_manager/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
