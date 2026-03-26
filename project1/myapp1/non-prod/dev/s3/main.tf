resource "aws_s3_bucket" "s3_bucket" {
  for_each = local.workspace["s3"]["names"]
  bucket   = "${local.service_name_prefix}-${each.key}"
  tags     = merge(local.common_tags, tomap({ "Name" : "${local.service_name_prefix}-${each.key}" }))
}

resource "aws_s3_bucket_ownership_controls" "s3_bucket_ownership" {
  for_each = local.workspace["s3"]["names"]
  bucket   = lookup(tomap({ for k, bd in aws_s3_bucket.s3_bucket : k => bd.id }), each.key, "")
  rule {
    object_ownership = each.value["object_ownership"]
  }
}

resource "aws_s3_bucket_acl" "s3_bucket_acl" {
  depends_on = [aws_s3_bucket_ownership_controls.s3_bucket_ownership]
  for_each   = local.workspace["s3"]["names"]
  bucket     = lookup(tomap({ for k, bd in aws_s3_bucket.s3_bucket : k => bd.id }), each.key, "")
  acl        = each.value["acl"]
}

resource "aws_s3_bucket_public_access_block" "public_access_block_input" {
  for_each                = local.workspace["s3"]["names"]
  bucket                  = lookup(tomap({ for k, bd in aws_s3_bucket.s3_bucket : k => bd.id }), each.key, "")
  block_public_acls       = each.value["block_public_acls"]
  ignore_public_acls      = each.value["ignore_public_acls"]
  block_public_policy     = each.value["block_public_policy"]
  restrict_public_buckets = each.value["restrict_public_buckets"]
}

data "template_file" "bucket_policy_template" {
  for_each = local.workspace["s3"]["names"]
  template = file("${path.module}/s3_bucket_policy.tpl")
  vars = {
    bucket_name = lookup(tomap({ for k, bd in aws_s3_bucket.s3_bucket : k => bd.id }), each.key, "")
    account_id      = local.workspace_aws["account_id"]
    distribution_id = each.value["distribution_id"]
  }
}

resource "aws_s3_bucket_policy" "s3_bucket_policy" {
  for_each = local.workspace["s3"]["names"]
  bucket   = lookup(tomap({ for k, bd in aws_s3_bucket.s3_bucket : k => bd.id }), each.key, "")
  policy   = lookup(tomap({ for k, bd in data.template_file.bucket_policy_template : k => bd.rendered }), each.key, "")
}
