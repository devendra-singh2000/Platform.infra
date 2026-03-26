resource "aws_security_group" "lambda_sg" {
  name        = "${local.service_name_prefix}-lambda-sg"
  description = "lambda security group"
  vpc_id      = data.aws_vpc.selected.id
  tags        = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-lambda-sg" }))

  egress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [data.aws_security_group.vpc_endpoint.id]
    description     = "Allow traffic to VPC Endpoints"
  }

  egress {
    from_port = 443
    to_port   = 443
    protocol  = "tcp"
    prefix_list_ids = [
      data.aws_ec2_managed_prefix_list.s3_prefix.id
    ]
    description = "Allow traffic to S3 Endpoints"
  }

  egress {
    from_port   = 9200
    to_port     = 9200
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Allow Elasticsearch for logs"
  }

}

