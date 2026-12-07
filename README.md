# Zeus

Microservices e-commerce platform, deployed on two clouds side by side.

| Directory | What | Status |
|-----------|------|--------|
| [`aws/`](aws/README.md) | Original platform: services (RabbitMQ, Postgres, ECR), Helm charts + Argo CD, Terraform (multi-account, EKS) | Live |
| [`gcp/`](gcp/README.md) | GCP rebuild: refactored services (Pub/Sub, Workload Identity, FCM), Terraform, Argo CD deploy config | In progress |

CI lives in `.github/workflows/`; workflows are prefixed `aws-*` / `gcp-*` and
path-filtered to their tree. `pre-commit.yml` is repo-wide.
