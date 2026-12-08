locals {
  github_oidc_provider_url = "https://token.actions.githubusercontent.com"

  # A job that uses a GitHub environment gets this subject instead of the branch one.
  github_environment_subjects = {
    for env in ["shared-services", "dev", "staging", "prod"] :
    env => "repo:${var.github_owner}/${var.github_repository}:environment:${env}"
  }

  github_pull_request_subject = "repo:${var.github_owner}/${var.github_repository}:pull_request"
}
