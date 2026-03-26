output "ssm_parameter" {
  value = tomap({ for k, bd in module.ssm_parameter_cloudwatch : k => bd.ssm_parameter_name })
}
