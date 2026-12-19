output "alarm_names" {
  description = "CloudWatch alarms that email on failure and on recovery"
  value       = [for alarm in aws_cloudwatch_metric_alarm.main : alarm.alarm_name]
}

output "alarm_topic_arn" {
  description = "SNS topic the alarms publish to"
  value       = aws_sns_topic.alarms.arn
}
