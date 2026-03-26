
#comment below code before applying eks module first time and also comment
# ( data "aws_eks_cluster" "cluster" ) this block  from data.tf file

locals {
  oidc_provider = trimprefix(data.aws_eks_cluster.cluster.identity[0].oidc[0].issuer, "https://")
}

############################################
#         Create Service Account
############################################
resource "kubernetes_service_account" "this" {
  #count = local.workspace["eks_cluster"]["serviceaccount"]["enabled"] ? (local.workspace["eks_cluster"]["serviceaccount"]["use_existing_service_account"] ? 0 : 1) : 0
  count = local.workspace["eks_cluster"]["serviceaccount"]["use_existing_service_account"] ? 1 : 0
  metadata {
    name      = local.workspace["eks_cluster"]["serviceaccount"]["service_account_name"]
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.this.arn
    }
  }
}

#############################################
##       Use existing Service Account
#############################################
data "kubernetes_service_account" "this" {
  count = local.workspace["eks_cluster"]["serviceaccount"]["use_existing_service_account"] ? 1 : 0
  metadata {
    name      = local.workspace["eks_cluster"]["serviceaccount"]["service_account_name"]
    namespace = "kube-system"
  }
}
resource "kubernetes_annotations" "link_role_to_service_account" {
  count = local.workspace["eks_cluster"]["serviceaccount"]["use_existing_service_account"] ? 1 : 0
  api_version = "v1"
  kind        = "ServiceAccount"
  metadata {
    name      = local.workspace["eks_cluster"]["serviceaccount"]["service_account_name"]
    namespace = "kube-system"
  }
  annotations = {
    "eks.amazonaws.com/role-arn" = aws_iam_role.this.arn
  }
  depends_on = [
    data.kubernetes_service_account.this
  ]
}

############################################
#                   AWS
############################################

data "template_file" "policy_ops_alb" {
  template = file("${path.module}/policy-files/serviceaccount_policy.tpl")
}

resource "aws_iam_policy" "alb_policy" {
  name        = "${local.service_name_prefix}-alb-policy"
  path        = local.workspace["eks_cluster"]["iam"]["path"]
  description = "${local.service_name_prefix}-alb-policy"
  policy      = data.template_file.policy_ops_alb.rendered
  tags        = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-alb-policy" }))
}

resource "aws_iam_role" "this" {
  name = local.workspace["eks_cluster"]["serviceaccount"]["role_name"]
  assume_role_policy = jsonencode(
    {
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Action = "sts:AssumeRoleWithWebIdentity"
          Principal = {
            Federated = "arn:aws:iam::${local.workspace["aws"]["account_id"]}:oidc-provider/${local.oidc_provider}"
          }
          Condition = {
            StringEquals = {
              "${local.oidc_provider}:aud" = "sts.amazonaws.com"
              "${local.oidc_provider}:sub" = "system:serviceaccount:kube-system:${local.workspace["eks_cluster"]["serviceaccount"]["service_account_name"]}"
            }
          }
        }
      ]
    }
  )
  tags         = merge(local.common_tags, tomap({ "Name" : local.service_name_prefix }))
}

resource "aws_iam_role_policy_attachment" "alb_policy_attachment" {
  role       = resource.aws_iam_role.this.name
  policy_arn = aws_iam_policy.alb_policy.arn
}