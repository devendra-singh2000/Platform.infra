terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "shared-services/ec2/ssm/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}