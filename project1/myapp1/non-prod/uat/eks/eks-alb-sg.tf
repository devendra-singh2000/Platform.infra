resource "aws_security_group" "eks_alb_sg" {
  name        = "${local.service_name_prefix}-alb-sg"
  tags        = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-alb-sg" }))
  description = "Kubernetes node communication security group"
  vpc_id      = data.aws_vpc.selected.id


  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    prefix_list_ids = [
      data.aws_ec2_managed_prefix_list.s3_prefix.id
    ]
    description = "Allow HTTP traffic from internet to Node groups"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS traffic from internet to Node groups"
  }

  egress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.private : s.cidr_block]
    description = "Allow HTTP traffic from internet to Node groups"
  }
}