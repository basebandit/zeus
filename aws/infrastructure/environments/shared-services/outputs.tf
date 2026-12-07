output "ecr_repository_urls" {
  description = "Map of service name to ECR repository URL."
  value       = module.ecr.repository_urls
}

output "ecr_reader_role_arn" {
  description = "ARN of the cross-account ECR reader role. Pass as var.ecr_pull_role_arn in workload envs."
  value       = module.ecr.reader_role_arn
}
