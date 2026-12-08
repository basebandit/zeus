resource "aws_iam_openid_connect_provider" "github_shared_services" {
  provider = aws.shared_services

  url = local.github_oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

resource "aws_iam_role" "github_actions_terraform_shared_services" {
  provider = aws.shared_services

  name        = "GitHubActionsTerraformApplyRole"
  description = "Apply role assumed by GitHub Actions to run terraform apply in shared-services."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsOidc"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_shared_services.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = local.github_environment_subjects["shared-services"]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_shared_services_admin" {
  provider = aws.shared_services

  role       = aws_iam_role.github_actions_terraform_shared_services.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role" "github_actions_terraform_plan_shared_services" {
  provider = aws.shared_services

  name        = "GitHubActionsTerraformPlanRole"
  description = "Plan role assumed by GitHub Actions to run terraform plan on pull requests in shared-services (read-only)."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsPullRequests"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_shared_services.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = local.github_pull_request_subject
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_plan_shared_services_readonly" {
  provider = aws.shared_services

  role       = aws_iam_role.github_actions_terraform_plan_shared_services.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_openid_connect_provider" "github_dev" {
  provider = aws.dev

  url = local.github_oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

resource "aws_iam_role" "github_actions_terraform_dev" {
  provider = aws.dev

  name        = "GitHubActionsTerraformApplyRole"
  description = "Apply role assumed by GitHub Actions to run terraform apply in dev."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsOidc"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_dev.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = local.github_environment_subjects["dev"]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_dev_admin" {
  provider = aws.dev

  role       = aws_iam_role.github_actions_terraform_dev.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role" "github_actions_terraform_plan_dev" {
  provider = aws.dev

  name        = "GitHubActionsTerraformPlanRole"
  description = "Plan role assumed by GitHub Actions to run terraform plan on pull requests in dev (read-only)."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsPullRequests"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_dev.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = local.github_pull_request_subject
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_plan_dev_readonly" {
  provider = aws.dev

  role       = aws_iam_role.github_actions_terraform_plan_dev.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_openid_connect_provider" "github_staging" {
  provider = aws.staging

  url = local.github_oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

resource "aws_iam_role" "github_actions_terraform_staging" {
  provider = aws.staging

  name        = "GitHubActionsTerraformApplyRole"
  description = "Apply role assumed by GitHub Actions to run terraform apply in staging."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsOidc"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_staging.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = local.github_environment_subjects["staging"]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_staging_admin" {
  provider = aws.staging

  role       = aws_iam_role.github_actions_terraform_staging.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_openid_connect_provider" "github_prod" {
  provider = aws.prod

  url = local.github_oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

resource "aws_iam_role" "github_actions_terraform_prod" {
  provider = aws.prod

  name        = "GitHubActionsTerraformApplyRole"
  description = "Apply role assumed by GitHub Actions to run terraform apply in prod."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowGitHubActionsOidc"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_prod.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = local.github_environment_subjects["prod"]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "github_actions_prod_admin" {
  provider = aws.prod

  role       = aws_iam_role.github_actions_terraform_prod.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
