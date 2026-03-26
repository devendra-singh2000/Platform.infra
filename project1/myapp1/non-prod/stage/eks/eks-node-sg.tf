resource "aws_security_group" "eks_node_sg" {
  name        = "${local.service_name_prefix}-node-sg"
  tags        = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-node-sg" }))
  description = "Kubernetes node communication security group"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from Node groups to cluster API"
  }

  ingress {
    from_port       = 10250
    to_port         = 10250
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from Node kubelets to cluster API"
  }

  ingress {
    from_port   = 10250
    to_port     = 10250
    protocol    = "tcp"
    self        = true
    description = "Allow traffic from Node kubelets to Node kubelets"
  }

  egress {
    from_port   = 10250
    to_port     = 10250
    protocol    = "tcp"
    self        = true
    description = "Allow traffic from Node kubelets to Node kubelets"
  }

  ingress {
    from_port       = 53
    to_port         = 53
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from Node to cluster"
  }

  ingress {
    from_port       = 53
    to_port         = 53
    protocol        = "udp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from Node to cluster"
  }

  egress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from Node to cluster API"
  }

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    self        = true
    description = "Node to node CoreDNS"
  }

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    self        = true
    description = "Node to node CoreDNS"
  }

  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    self        = true
    description = "Node to node CoreDNS"
  }

  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    self        = true
    description = "Node to node CoreDNS"
  }

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS traffic from Node groups to internet"
  }
  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP traffic from Node groups to internet"
  }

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

   ingress {
    from_port       = 0
    to_port         = 65535
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster_sg.id]
    description     = "Allow traffic from cluster to Node groups"
  }

  # Application related
  ingress {
    from_port       = 0
    to_port         = 65535
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_alb_sg.id]
    description     = "Allow traffic from Load balancer to Node groups"
  }


  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.private : s.cidr_block]
    description = "Allow HTTP traffic from node group to load balancer SG"
  }

  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
    description = "Allow traffic from Node pods to Node pods"
  }
  egress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
    description = "Allow traffic from Node pods to Node pods"
  }

  egress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.database : s.cidr_block]
    description = "Allow DB traffic from Node groups to internet"
  }


  egress {
    from_port   = 9200
    to_port     = 9200
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "access elasticsearch"
  }


}