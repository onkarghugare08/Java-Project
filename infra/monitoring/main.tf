# Budget and alarms for the live stack. Kept apart from infra/live and applied by hand,
# so the deploy pipeline needs no access to it and can't switch its own alarms off.
# Cost: $0 (budgets are free, and the free tier covers 10 alarms and 1,000 emails a month).
# Whether the site answers from outside is checked by .github/workflows/uptime.yml.

# ---------------------------------------------------------------------- budget

# Counts what is really charged: credits are subtracted first.
resource "aws_budgets_budget" "monthly" {
  name         = "${var.name}-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = {
      half     = { type = "ACTUAL", percent = 50 }
      nearly   = { type = "ACTUAL", percent = 90 }
      over     = { type = "ACTUAL", percent = 100 }
      forecast = { type = "FORECASTED", percent = 100 }
    }

    content {
      notification_type          = notification.value.type
      threshold                  = notification.value.percent
      threshold_type             = "PERCENTAGE"
      comparison_operator        = "GREATER_THAN"
      subscriber_email_addresses = [var.alert_email]
    }
  }
}

# ---------------------------------------------------------------------- alarms

#trivy:ignore:AWS-0095 CloudWatch can't publish through the free AWS-managed key, a customer-managed key costs $1/month, and alarm texts hold no secrets.
resource "aws_sns_topic" "alarms" {
  name = "${var.name}-alarms"
}

# AWS emails a confirmation link; nothing is delivered until it is clicked.
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

locals {
  backend  = { FunctionName = "${var.name}-backend" }
  database = { DBInstanceIdentifier = "${var.name}-db" }

  # Each alarm looks at 5-minute periods and fires after "periods" bad ones in a row.
  alarms = {
    backend-errors = {
      description = "The backend Lambda crashed or timed out. Check the log group /aws/lambda/${var.name}-backend."
      namespace   = "AWS/Lambda", metric = "Errors", dimensions = local.backend
      statistic   = "Sum", comparison = "GreaterThanOrEqualToThreshold", threshold = 1
      periods     = 1, missing = "notBreaching"
    }
    backend-5xx = {
      description = "Visitors got 3 or more server errors in 5 minutes. Check the log group /aws/lambda/${var.name}-backend."
      namespace   = "AWS/Lambda", metric = "Url5xxCount", dimensions = local.backend
      statistic   = "Sum", comparison = "GreaterThanOrEqualToThreshold", threshold = 3
      periods     = 1, missing = "notBreaching"
    }
    backend-throttled = {
      description = "Requests were refused because the Lambda concurrency limit was reached: a traffic spike or abuse."
      namespace   = "AWS/Lambda", metric = "Throttles", dimensions = local.backend
      statistic   = "Sum", comparison = "GreaterThanOrEqualToThreshold", threshold = 1
      periods     = 1, missing = "notBreaching"
    }
    database-down = {
      # A running database always reports this metric, and it is never below 0:
      # only missing data (stopped, failed or deleted) can fire the alarm.
      description = "The database has sent no metrics for 15 minutes: it is stopped, failed or deleted."
      namespace   = "AWS/RDS", metric = "DatabaseConnections", dimensions = local.database
      statistic   = "Maximum", comparison = "LessThanThreshold", threshold = 0
      periods     = 3, missing = "breaching"
    }
    database-cpu = {
      description = "Database CPU above 80% for 15 minutes. Long bursts on a t4g instance also cost extra."
      namespace   = "AWS/RDS", metric = "CPUUtilization", dimensions = local.database
      statistic   = "Average", comparison = "GreaterThanThreshold", threshold = 80
      periods     = 3, missing = "missing"
    }
    database-storage = {
      description = "Less than 2 GB of the database's 20 GB is free. When it fills up, the database stops."
      namespace   = "AWS/RDS", metric = "FreeStorageSpace", dimensions = local.database
      statistic   = "Minimum", comparison = "LessThanThreshold", threshold = 2 * 1024 * 1024 * 1024
      periods     = 1, missing = "missing"
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "main" {
  for_each = local.alarms

  alarm_name          = "${var.name}-${each.key}"
  alarm_description   = each.value.description
  namespace           = each.value.namespace
  metric_name         = each.value.metric
  dimensions          = each.value.dimensions
  statistic           = each.value.statistic
  comparison_operator = each.value.comparison
  threshold           = each.value.threshold
  period              = 300
  evaluation_periods  = each.value.periods
  treat_missing_data  = each.value.missing

  alarm_actions = [aws_sns_topic.alarms.arn]
  ok_actions    = [aws_sns_topic.alarms.arn]
}
