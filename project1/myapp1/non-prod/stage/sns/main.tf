resource "aws_sns_topic" "sns_topic" {
  for_each     = local.workspace["sns"]["names"]
  name         = "${local.service_name_prefix}-${each.key}"
  display_name = "${local.common["project"]} ${terraform.workspace} ${each.value["display_name"]}"
  tags         = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-${each.key}" }))
}
