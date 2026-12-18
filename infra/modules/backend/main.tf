# The backend (Tomcat + JSPs) as a Lambda function running the ngo-backend container
# image, reached through a function URL that only CloudFront uses (secret header).

data "aws_ecr_repository" "backend" {
  name = var.ecr_repository_name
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

resource "aws_iam_role" "backend" {
  name               = "${var.name}-backend"
  assume_role_policy = data.aws_iam_policy_document.assume_lambda.json
}

# Least privilege: write its own logs, and manage the network interfaces it needs in
# the VPC. Nothing else: the function never calls other AWS services.
resource "aws_iam_role_policy_attachment" "vpc_access" {
  role       = aws_iam_role.backend.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

#trivy:ignore:AWS-0017 Customer-managed KMS key costs $1/month; logs are encrypted by CloudWatch by default.
resource "aws_cloudwatch_log_group" "backend" {
  name              = "/aws/lambda/${var.name}-backend"
  retention_in_days = var.log_retention_days
}

#trivy:ignore:AWS-0066 X-Ray tracing is not enabled to stay within the free tier.
resource "aws_lambda_function" "backend" {
  function_name = "${var.name}-backend"
  description   = "Save Poor backend: Tomcat 9 + JSP via Lambda Web Adapter"
  role          = aws_iam_role.backend.arn

  package_type  = "Image"
  image_uri     = "${data.aws_ecr_repository.backend.repository_url}:${var.image_tag}"
  architectures = ["arm64"]
  memory_size   = var.memory_mb
  timeout       = 30

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [var.security_group_id]
  }

  environment {
    variables = {
      DB_URL              = "jdbc:postgresql://${var.database_address}:${var.database_port}/${var.database_name}?stringtype=unspecified&sslmode=require"
      DB_USER             = var.database_username
      DB_PASSWORD         = var.database_password
      ADMIN_EMAIL         = var.admin_email
      ADMIN_PASSWORD_HASH = var.admin_password_hash
      NGO_ORIGIN_SECRET   = var.origin_secret
      NGO_PAYMENT_DEMO    = "true"
      # Faster cold starts: skip the JIT's slow optimising tier (fine for short requests).
      JAVA_TOOL_OPTIONS = "-XX:+TieredCompilation -XX:TieredStopAtLevel=1"
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.vpc_access,
    aws_cloudwatch_log_group.backend,
  ]
}

# Public URL, but the app refuses requests without CloudFront's secret header.
# (CloudFront origin access control can't sign browser form POSTs to a Lambda URL.)
resource "aws_lambda_function_url" "backend" {
  function_name      = aws_lambda_function.backend.function_name
  authorization_type = "NONE"
  invoke_mode        = "BUFFERED"
}
