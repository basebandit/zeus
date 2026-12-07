locals {
  # who in each workload account may use its state prefix: the CI apply and plan roles and the SSO admin role.
  state_principals = {
    for env, account_id in var.state_access_accounts : env => [
      "arn:aws:iam::${account_id}:role/GitHubActionsTerraformApplyRole",
      "arn:aws:iam::${account_id}:role/GitHubActionsTerraformPlanRole",
      "arn:aws:iam::${account_id}:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_AdministratorAccess_*"
    ]
  }
}