# Lets GitHub Actions deploy without any stored AWS keys: a job on the main branch swaps
# its short-lived GitHub token for temporary AWS credentials (OIDC).
#
# The role can ship the app but not reshape the foundation: IAM, the network and the
# database are read-only to it, and it can't delete infrastructure. Changes to those
# are applied by a person with scripts/deploy-aws.sh.

data "aws_iam_policy_document" "assume_github" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # Only workflows running on main of this exact repository; never pull requests or forks.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.github_subject_prefix}:ref:refs/heads/main"]
    }
  }
}

locals {
  account_id = data.aws_caller_identity.current.account_id
  live_name  = "${var.project}-prod"
  live_state = "${aws_s3_bucket.state.arn}/live/terraform.tfstate"
  site_arn   = "arn:aws:s3:::${local.live_name}-site-${local.account_id}"
}

#trivy:ignore:AWS-0057 Wildcard resources are only used where AWS has no resource-level permissions, or for read-only calls.
data "aws_iam_policy_document" "github_deploy" {
  statement {
    sid       = "ListState"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    sid       = "ReadBootstrapState"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.state.arn}/bootstrap/terraform.tfstate"]
  }

  statement {
    sid       = "WriteLiveState"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = [local.live_state, "${local.live_state}.tflock"]
  }

  statement {
    sid       = "ReleaseStateLock"
    actions   = ["s3:DeleteObject"]
    resources = ["${local.live_state}.tflock"]
  }

  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "PushBackendImage"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:GetDownloadUrlForLayer",
      "ecr:GetRepositoryPolicy",
      "ecr:InitiateLayerUpload",
      "ecr:ListTagsForResource",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [aws_ecr_repository.backend.arn]
  }

  statement {
    sid = "UpdateBackendFunction"
    actions = [
      "lambda:Get*",
      "lambda:List*",
      "lambda:UpdateFunctionCode",
      "lambda:UpdateFunctionConfiguration",
    ]
    resources = ["arn:aws:lambda:${var.region}:${local.account_id}:function:${local.live_name}-backend"]
  }

  statement {
    sid       = "PublishSiteFiles"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${local.site_arn}/*"]
  }

  statement {
    sid       = "ReadSiteBucket"
    actions   = ["s3:ListBucket", "s3:GetBucket*", "s3:Get*Configuration"]
    resources = [local.site_arn]
  }

  statement {
    sid       = "RefreshCloudFront"
    actions   = ["cloudfront:CreateInvalidation", "cloudfront:UpdateDistribution"]
    resources = ["arn:aws:cloudfront::${local.account_id}:distribution/*"]
  }

  # What "terraform plan" reads to compare the live stack with the code.
  statement {
    sid = "ReadForPlan"
    actions = [
      "cloudfront:Get*",
      "cloudfront:List*",
      "ec2:Describe*",
      "logs:DescribeLogGroups",
      "logs:ListTagsForResource",
      "rds:DescribeDBInstances",
      "rds:DescribeDBSubnetGroups",
      "rds:ListTagsForResource",
      "ssm:DescribeParameters",
    ]
    resources = ["*"]
  }

  statement {
    sid = "ReadBackendRole"
    actions = [
      "iam:GetRole",
      "iam:ListAttachedRolePolicies",
      "iam:ListRolePolicies",
    ]
    resources = ["arn:aws:iam::${local.account_id}:role/${local.live_name}-backend"]
  }

  statement {
    sid       = "ReadDatabaseParameter"
    actions   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:ListTagsForResource"]
    resources = ["arn:aws:ssm:${var.region}:${local.account_id}:parameter/${local.live_name}/*"]
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "github_deploy" {
  name                 = "${var.project}-github-deploy"
  description          = "GitHub Actions on main: deploy the app to ${local.live_name}"
  assume_role_policy   = data.aws_iam_policy_document.assume_github.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy" "github_deploy" {
  name   = "deploy"
  role   = aws_iam_role.github_deploy.id
  policy = data.aws_iam_policy_document.github_deploy.json
}
