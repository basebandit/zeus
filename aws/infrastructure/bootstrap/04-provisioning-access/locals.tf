locals {
  github_oidc_provider_url = "https://token.actions.githubusercontent.com"

  github_branch_subjects = [
    for branch in var.github_branches :
    "repo:${var.github_owner}/${var.github_repository}:ref:refs/heads/${branch}"
  ]

  # A job that uses a GitHub environment gets this subject instead of the branch one.
  github_environment_subjects = {
    for env in ["dev", "staging", "prod"] :
    env => "repo:${var.github_owner}/${var.github_repository}:environment:${env}"
  }

  github_pull_request_subject = "repo:${var.github_owner}/${var.github_repository}:pull_request"
}
