output "secret_manager_id" {
  value = tomap({ for k, bd in aws_secretsmanager_secret.secret : k => bd.id })
}

output "secret_manager_arn" {
  value = tomap({ for k, bd in aws_secretsmanager_secret.secret : k => bd.arn })
}