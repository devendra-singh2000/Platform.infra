output "sns_arn" {
  value = tomap({
    for k, value in aws_sns_topic.sns_topic :
    k => value.arn
  })
}