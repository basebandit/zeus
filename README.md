# Zeus

A multi-account AWS platform built with Terraform, EKS and Argo CD, running an event-driven e-commerce
app in Go, Java, Python and TypeScript. A Google Cloud version is in progress.

## What it shows

- **Accounts as code:** AWS Organization and IAM Identity Center in Terraform
- **Keyless CI:** GitHub Actions plans on pull requests and applies only on a manual, approved run, using OIDC
- **GitOps:** Argo CD app-of-apps with Image Updater
- **Workload security:** EKS Pod Identity, and secrets from AWS Secrets Manager through External Secrets
- **Event-driven services:** an order saga over RabbitMQ, with compensation when stock or payment fails

## Status

| Cloud | README | What | Status |
|-------|--------|------|--------|
| AWS | [aws/README.md](aws/README.md) | Original platform: services (RabbitMQ, Postgres, ECR), Helm charts + Argo CD, Terraform (multi-account Organization, EKS) | Accounts and CI access applied; dev cluster applied 2026-12-08, current state unverified |
| GCP | [gcp/README.md](gcp/README.md) | Rebuild: refactored services (Pub/Sub, Workload Identity, FCM), Terraform, Argo CD deploy config | In progress, not on `main` yet |

## Start here

- **Run the apps locally:** [aws/README.md → Run the whole stack locally](aws/README.md#run-the-whole-stack-locally)
- **Get cloud access** (accounts, users, CLI profiles): [aws/README.md → Accounts and access](aws/README.md#-accounts-and-access)
- **Provision infrastructure** (what to apply, in which order, as which user): [aws/README.md → Run order](aws/README.md#-run-order)

## Repository layout

```
.github/workflows/   CI: aws-*.yml, path-filtered to aws/; pre-commit.yml is repo-wide
aws/                 everything deployed on AWS (apps, charts, infrastructure, docs, tests)
gcp/                 GCP version (in progress)
```
