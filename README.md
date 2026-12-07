# Zeus

Microservices e-commerce platform, deployed on two clouds side by side.

| Cloud | README | What | Status |
|-------|--------|------|--------|
| AWS | [aws/README.md](aws/README.md) | Original platform: services (RabbitMQ, Postgres, ECR), Helm charts + Argo CD, Terraform (multi-account Organization, EKS) | Live |
| GCP | [gcp/README.md](gcp/README.md) | Rebuild: refactored services (Pub/Sub, Workload Identity, FCM), Terraform, Argo CD deploy config | In progress |

## Start here

- **Run the apps locally:** [aws/README.md → Run the whole stack locally](aws/README.md#run-the-whole-stack-locally)
- **Get cloud access** (accounts, users, CLI profiles): [aws/README.md → Accounts and access](aws/README.md#-accounts-and-access)
- **Provision infrastructure** (what to apply, in which order, as which user): [aws/README.md → Run order](aws/README.md#-run-order)

## Repository layout

```
.github/workflows/   CI: aws-*.yml and gcp-*.yml, path-filtered to their tree; pre-commit.yml is repo-wide
aws/                 everything deployed on AWS (apps, charts, infrastructure, docs, tests)
gcp/                 everything deployed on GCP
```
