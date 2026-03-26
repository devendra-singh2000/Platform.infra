terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "app-services/s3/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}