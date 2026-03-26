data "aws_vpc" "selected" {
  filter {
    name   = "tag:Name"
    values = [local.service_name_prefix]
  }
  filter {
    name   = "tag:Scope"
    values = ["VPC"]
  }
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  filter {
    name   = "owner-alias"
    values = ["amazon"]
  }
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm*"]
  }
  owners = ["amazon"]
}

/* data "template_file" "user_data" {
  template = file("${path.module}/user_data.sh")
} */

data "aws_subnets" "public" {
  filter {
    name   = "tag:Name"
    values = ["${local.service_name_prefix}-public-*"]
  }
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  filter {
    name   = "tag:Scope"
    values = ["public"]
  }
}