terraform {
  backend "s3" {
    bucket  = "generic-terraform"
    key     = "shared-services/ec2/instances/elasticsearch-kibana/main.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}


data "terraform_remote_state" "security_group" {
  backend   = "s3"
  workspace = local.workspace_common["environment"]

  config = {
    bucket  = "generic-terraform"
    encrypt = true
    key     = "shared-services/ec2/security-group/main.tfstate"
    region  = "us-east-1"
  }
}

data "terraform_remote_state" "iam_role" {
  backend   = "s3"
  workspace = local.workspace_common["environment"]

  config = {
    bucket  = "generic-terraform"
    encrypt = true
    key     = "shared-services/iam/main.tfstate"
    region  = "us-east-1"
  }
}

data "terraform_remote_state" "ssm" {
  backend   = "s3"
  workspace = local.workspace_common["environment"]

  config = {
    bucket  = "generic-terraform"
    encrypt = true
    key     = "shared-services/ec2/ssm/main.tfstate"
    region  = "us-east-1"
  }
}