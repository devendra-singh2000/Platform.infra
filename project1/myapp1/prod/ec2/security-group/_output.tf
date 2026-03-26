output "elasticsearch_sg" {
  value = aws_security_group.elasticsearch_kibana_sg.id
}

output "jenkins_sg" {
  value = aws_security_group.jenkins_sg.id
}

output "vpn_sg" {
  value = aws_security_group.vpn_sg.id
}

output "lambda_sg" {
  value = aws_security_group.lambda_sg.id
}

output "grafana_sg" {
  value = aws_security_group.grafana_sg.id
}