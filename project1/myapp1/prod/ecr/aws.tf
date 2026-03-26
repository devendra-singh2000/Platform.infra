terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "shared-services/ecs/ecr/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}