# AI incident assistant: when an alarm fires, a Lambda function collects logs, metrics and
# recent deploys, asks Claude for the likely cause, and emails the answer (see assistant/).
# With assistant_provider = "none" (free) it emails the evidence and the runbook's advice.
# Build the package first: bash scripts/build-assistant.sh

locals {
  assistant   = "${var.name}-assistant"
  account_id  = data.aws_caller_identity.current.account_id
  use_bedrock = var.assistant_provider == "bedrock"
  api_key     = "/${var.name}/assistant/anthropic-api-key"
  claude      = "anthropic.claude-opus-5-5"
}

data "aws_caller_identity" "current" {}

data "archive_file" "assistant" {
  type        = "zip"
  source_dir  = "${path.module}/../../assistant/build"
  output_path = "${path.module}/assistant.zip"
}

# One row per day: how many reports were written (see the daily limit in handler.py).
#trivy:ignore:AWS-0024 A daily counter needs no backups.
#trivy:ignore:AWS-0025 Customer-managed KMS key costs $1/month; the table only holds a counter.
resource "aws_dynamodb_table" "assistant_usage" {
  name         = "${local.assistant}-usage"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "day"

  attribute {
    name = "day"
    type = "S"
  }

  ttl {
    attribute_name = "expires"
    enabled        = true
  }
}

data "aws_iam_policy_document" "assume_lambda" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Read-only for the site. It deliberately can't read the backend function's settings:
# they contain the database password.
#trivy:ignore:AWS-0057 Wildcard only for metrics, which have no resource-level permissions, and log streams.
data "aws_iam_policy_document" "assistant" {
  statement {
    sid       = "WriteOwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.assistant.arn}:*"]
  }

  statement {
    sid       = "ReadBackendLogs"
    actions   = ["logs:FilterLogEvents"]
    resources = ["arn:aws:logs:${var.region}:${local.account_id}:log-group:/aws/lambda/${var.name}-backend:*"]
  }

  statement {
    sid       = "ReadMetrics"
    actions   = ["cloudwatch:GetMetricData"]
    resources = ["*"]
  }

  statement {
    sid       = "ReadDatabaseStatus"
    actions   = ["rds:DescribeDBInstances"]
    resources = ["arn:aws:rds:${var.region}:${local.account_id}:db:${var.name}-db"]
  }

  statement {
    sid       = "ReadDeploys"
    actions   = ["ecr:DescribeImages"]
    resources = ["arn:aws:ecr:${var.region}:${local.account_id}:repository/${var.project}-backend"]
  }

  statement {
    sid       = "CountReports"
    actions   = ["dynamodb:UpdateItem"]
    resources = [aws_dynamodb_table.assistant_usage.arn]
  }

  statement {
    sid       = "SendReport"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alarms.arn]
  }

  dynamic "statement" {
    for_each = var.assistant_provider == "anthropic" ? [1] : []

    content {
      sid       = "ReadApiKey"
      actions   = ["ssm:GetParameter"]
      resources = ["arn:aws:ssm:${var.region}:${local.account_id}:parameter${local.api_key}"]
    }
  }

  dynamic "statement" {
    for_each = local.use_bedrock ? [1] : []

    content {
      sid     = "AskClaudeOnBedrock"
      actions = ["bedrock:InvokeModel"]
      resources = [
        "arn:aws:bedrock:${var.region}:${local.account_id}:inference-profile/global.${local.claude}",
        "arn:aws:bedrock:*::foundation-model/${local.claude}",
      ]
    }
  }
}

resource "aws_iam_role" "assistant" {
  name               = local.assistant
  assume_role_policy = data.aws_iam_policy_document.assume_lambda.json
}

resource "aws_iam_role_policy" "assistant" {
  name   = "assistant"
  role   = aws_iam_role.assistant.id
  policy = data.aws_iam_policy_document.assistant.json
}

#trivy:ignore:AWS-0017 Customer-managed KMS key costs $1/month; logs are encrypted by CloudWatch by default.
resource "aws_cloudwatch_log_group" "assistant" {
  name              = "/aws/lambda/${local.assistant}"
  retention_in_days = 14
}

# Outside the VPC: it needs the internet (Claude, GitHub) and never talks to the database.
#trivy:ignore:AWS-0066 X-Ray tracing is not needed for a function that runs a few times a month.
resource "aws_lambda_function" "assistant" {
  function_name    = local.assistant
  description      = "Explains CloudWatch alarms with Claude and emails the report"
  role             = aws_iam_role.assistant.arn
  filename         = data.archive_file.assistant.output_path
  source_code_hash = data.archive_file.assistant.output_base64sha256
  handler          = "handler.handler"
  runtime          = "python3.13"
  architectures    = ["arm64"]
  memory_size      = 512
  timeout          = 300

  environment {
    variables = {
      PROVIDER          = var.assistant_provider
      API_KEY_PARAMETER = local.api_key
      STACK_NAME        = var.name
      ECR_REPOSITORY    = "${var.project}-backend"
      GITHUB_REPOSITORY = var.github_repository
      TOPIC_ARN         = aws_sns_topic.alarms.arn
      USAGE_TABLE       = aws_dynamodb_table.assistant_usage.name
      DAILY_LIMIT       = tostring(var.assistant_daily_limit)
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.assistant,
    aws_iam_role_policy.assistant,
  ]
}

resource "aws_lambda_permission" "assistant" {
  statement_id  = "AlarmTopic"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.assistant.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alarms.arn
}

# Only alarms that start (not recoveries). Reports are plain text, which a body filter
# rejects, so the assistant never reacts to itself.
resource "aws_sns_topic_subscription" "assistant" {
  topic_arn           = aws_sns_topic.alarms.arn
  protocol            = "lambda"
  endpoint            = aws_lambda_function.assistant.arn
  filter_policy_scope = "MessageBody"
  filter_policy       = jsonencode({ NewStateValue = ["ALARM"] })

  depends_on = [aws_lambda_permission.assistant]
}
