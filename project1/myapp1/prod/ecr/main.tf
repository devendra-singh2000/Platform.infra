module "ecr_image" {
  for_each                    = local.workspace["ecr"]["names"]
  source                      = "../module/ecr"
  name                        = "${local.service_name_prefix}-${each.key}"
  all_image_expire_count      = each.value["all_image_expire_count"]
  untagged_image_expire_count = each.value["untagged_image_expire_count"]
  scan_on_push                = each.value["scan_on_push"]

  tags = merge(local.common_tags, {
    "Name" = "${local.service_name_prefix}-${each.key}"
  })
}
