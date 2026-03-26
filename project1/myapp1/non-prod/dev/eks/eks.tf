module "eks_cluster" {

  source          = "git::https://github.com/terraform-aws-modules/terraform-aws-eks.git?ref=v19.16.0"
  cluster_name    = local.service_name_prefix
  cluster_version = local.workspace["eks_cluster"]["version"]

  cluster_endpoint_private_access = local.workspace["eks_cluster"]["cluster_endpoint_private_access"]
  cluster_endpoint_public_access  = local.workspace["eks_cluster"]["cluster_endpoint_public_access"]

  vpc_id     = data.aws_vpc.selected.id
  subnet_ids = data.aws_subnets.private.ids

  create_cluster_security_group = false
  cluster_security_group_id     = aws_security_group.eks_cluster_sg.id

  create_node_security_group                 = false
  create_cluster_primary_security_group_tags = false
  node_security_group_id                     = aws_security_group.eks_node_sg.id

  create_iam_role = false
  iam_role_arn    = aws_iam_role.eks_cluster_role.arn

  cluster_tags = tomap({ "Name" : "${local.service_name_prefix}-cluster" })
  tags         = merge(local.common_tags, tomap({ "Name" : local.service_name_prefix }))

  create_cloudwatch_log_group            = true
  cloudwatch_log_group_retention_in_days = 7

  cluster_enabled_log_types = local.workspace["eks_cluster"]["cluster_enabled_log_types"]

  # Self managed node groups will not automatically create the aws-auth configmap so we need to
  create_aws_auth_configmap = false
  manage_aws_auth_configmap = true
  create                    = true
  aws_auth_roles = [
    {
      rolearn  = "arn:aws:iam::99999999999:role/non-prod-generic-jenkins-role"
      username = "non-prod-generic-jenkins-role"
      groups   = ["system:masters"]
    }
  ]
  aws_auth_users = [
    {
      userarn  = "arn:aws:iam::99999999999:user/prashant.gupta@generic.com"
      username = "prashant.gupta@generic.com"
      groups   = ["system:masters"]
    },
    {
      userarn  = "arn:aws:iam::99999999999:user/pankaj@generic.com"
      username = "pankaj@generic.com"
      groups   = ["system:masters"]
    }
  ]
  # aws_auth_accounts = [
  #   "685502069032"
  # ]

  #Cluster Level Addons
 # cluster_addons = local.workspace["eks_cluster"]["cluster_addons"]

  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    aws-ebs-csi-driver = {
      most_recent = true
    }
  }

  # EKS Managed Node Group(s)
  eks_managed_node_group_defaults = {
    use_name_prefix                 = false
    launch_template_use_name_prefix = false
    subnet_ids                      = data.aws_subnets.private.ids
    create_security_group           = false
    vpc_security_group_ids          = [aws_security_group.eks_node_sg.id]
    create_iam_role                 = false
    iam_role_arn                    = aws_iam_role.eks_node_role.arn
  }

  eks_managed_node_groups = local.workspace["eks_cluster"]["eks_managed_node_groups"]
}

provider "kubernetes" {
  host                   = module.eks_cluster.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks_cluster.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", local.service_name_prefix]
  }
}

provider "helm" {
  kubernetes {
    host                   = module.eks_cluster.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks_cluster.cluster_certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", local.service_name_prefix]
    }
  }
}
