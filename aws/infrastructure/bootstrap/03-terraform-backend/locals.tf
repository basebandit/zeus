locals {
  # who in each workload account may use its state prefix: the CI role and the SSO admin role.
  state_principals = {
    for env, account_id in var.state_access_accounts : env => [
      "arn:aws:iam::${account_id}:role/GithubActionsTerraformRole",
      "arn:aws:iam::${account_id}:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_AdministratorAccess_*"
    ]
  }
}