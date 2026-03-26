resource "aws_secretsmanager_secret" "secret" {
  for_each = local.workspace["secret"]
  name     = "${local.service_name_prefix}-${each.key}"
  tags     = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-${each.key}" }))
}

resource "aws_secretsmanager_secret_version" "sversion" {
  for_each      = local.workspace["secret"]
  secret_id     = lookup(tomap({ for k, bd in aws_secretsmanager_secret.secret : k => bd.id }), each.key, "")
  secret_string = jsonencode(each.value)
}
