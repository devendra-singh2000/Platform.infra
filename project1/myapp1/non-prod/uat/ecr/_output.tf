output "ecr_repo_url" {
  value = tomap({ for k, bd in module.ecr_image : k => bd.repository_url })
}