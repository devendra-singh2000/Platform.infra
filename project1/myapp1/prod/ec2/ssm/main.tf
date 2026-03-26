module "ssm_parameter_cloudwatch" {
  for_each       = local.workspace["parameter"]
  source         = "../../module/ec2/ssm"
  parameter_name = "${local.service_name_prefix}-${each.key}"
  tags           = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-${each.key}" }))
  value          = jsonencode(each.value["config"])
}
