resource "aws_security_group" "vpn_sg" {
  name        = "${local.service_name_prefix}-vpn-sg"
  description = "VPN security group"
  vpc_id      = data.aws_vpc.selected.id
  tags        = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-vpn-sg" }))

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
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 Jenkins via VPN Server"
  }

  egress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.database : s.cidr_block]
    description = "Access RDS MySql Aurora via VPN Server"
  }

  egress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.database : s.cidr_block]
    description = "Access Elastic-Cache Redis via VPN Server"
  }

  egress {
    from_port   = 5601
    to_port     = 5601
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 Kibana via VPN Server"
  }

  egress {
    from_port   = 9200
    to_port     = 9200
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 Elasticsearch via VPN Server"
  }

  egress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 Grafana via VPN Server"
  }

  egress {
    from_port   = 8086
    to_port     = 8086
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 InfluxDB via VPN Server"
  }

  egress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [for s in data.aws_subnet.app_tools : s.cidr_block]
    description = "Access EC2 Prometheus via VPN Server"
  }

  dynamic "ingress" {
    for_each = local.workspace["security_group"]["vpn"]["inbound"]
    iterator = each
    content {
      description     = each.value["description"]
      from_port       = each.value["from_port"]
      to_port         = each.value["to_port"]
      protocol        = each.value["protocol"]
      cidr_blocks     = contains(keys(each.value), "cidr_blocks") ? each.value["cidr_blocks"] : []
      security_groups = contains(keys(each.value), "security_groups") ? each.value["security_groups"] : []
      prefix_list_ids = contains(keys(each.value), "prefix_list_ids") ? each.value["prefix_list_ids"] : []
    }
  }

  dynamic "egress" {
    for_each = local.workspace["security_group"]["vpn"]["outbound"]
    iterator = each
    content {
      description     = each.value["description"]
      from_port       = each.value["from_port"]
      to_port         = each.value["to_port"]
      protocol        = each.value["protocol"]
      cidr_blocks     = contains(keys(each.value), "cidr_blocks") ? each.value["cidr_blocks"] : []
      security_groups = contains(keys(each.value), "security_groups") ? each.value["security_groups"] : []
      prefix_list_ids = contains(keys(each.value), "prefix_list_ids") ? each.value["prefix_list_ids"] : []
    }
  }

}