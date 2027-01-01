# Zeus — Event-Driven E-commerce on EKS (GitOps)

This repository contains both the **platform** (an Amazon EKS cluster provisioned with Terraform and
bootstrapped with Argo CD for GitOps) and the **e-commerce application** it runs: a set of
event-driven microservices plus a TanStack Start storefront.

---

## 🛍️ E-commerce Application (`apps/`)

A polyglot, event-driven shop. Services communicate over a shared **RabbitMQ** topic exchange
(`basebandit.events`) and coordinate an order **saga** (currently event-choreographed; see
[`apps/orders/SAGA_PATTERN.md`](apps/orders/SAGA_PATTERN.md), with a planned migration to Temporal).

| Service | Stack | Port | Responsibility |
|---|---|---|---|
| `web` | TypeScript / TanStack Start | 3000 | Storefront UI + BFF (calls the gateway only) |
| `gateway` | Go / Gin | 8081 | Single public edge: JWT validation, identity forwarding, routing |
| `auth` | Java / Spring Boot | 8084 | Registration, login, JWT issuance; publishes `user.registered` |
| `orders` | TypeScript / NestJS | 8080 | Cart, order lifecycle, **saga orchestrator** |
| `inventory` | Go / Gin | 8082 | Product catalog, stock reservation |
| `payments` | Python / FastAPI | 8083 | Payment processing |
| `shipping` | Python / FastAPI | 8085 | Fulfillment; owns `shipment.*` events |
| `notifications` | Java / Spring Boot | 8086 | Email on order/user events (via MailHog locally) |

```
Browser ─► web (SSR + BFF) ─► gateway (JWT edge) ─► auth │ orders │ inventory │ payments │ shipping
                                                     └──── RabbitMQ basebandit.events ────► notifications
```

Order flow: `order.created → inventory.reserved → payment.completed → order.confirmed →
shipment.shipped → order.shipped → (delivery) → order.delivered`, with compensation on
inventory/payment failure → `order.cancelled`.

### Run the whole stack locally

```bash
docker compose up --build          # all services + RabbitMQ + MailHog + per-service Postgres
./apps/inventory/seed-products.sh        # seed a 20-item demo catalog (with images)
```

Then open the storefront at http://localhost:3000 (RabbitMQ UI :15672, MailHog :8025). Each service
also has its own `docker-compose.yml` and `README.md` for isolated development.

---

## ☁️ Platform (Terraform + Argo CD)

**Status:** the AWS Organization, Identity Center, state backend and CI access are applied. The dev
cluster was applied on 2026-12-08 and its current state is unverified; see [Run order](#-run-order).

Terraform builds a multi-account AWS Organization, then an EKS cluster in the dev account, then
bootstraps Argo CD, which syncs the apps from `charts/` on `main`.

- **VPC + EKS** with managed node groups, **EKS Pod Identity** for workload IAM
- **Argo CD** + **Image Updater** installed by Terraform, apps delivered GitOps-style
- **Secrets** in AWS Secrets Manager, surfaced to pods by External Secrets

---

## 👤 Accounts and access

| Account | ID | OU | Holds |
|---------|----|----|-------|
| admin (management) | `<ADMIN_ACCOUNT_ID>` | Root | Organization, IAM Identity Center, budgets |
| shared | `<SHARED_ACCOUNT_ID>` | Infrastructure | Terraform state bucket `zeus-tfstate-<SHARED_ACCOUNT_ID>`, CloudTrail logs, ECR |
| dev | `<DEV_ACCOUNT_ID>` | Workloads | EKS cluster, Argo CD, apps |
| staging | `<STAGING_ACCOUNT_ID>` | Workloads | (not provisioned yet) |
| prod | `<PROD_ACCOUNT_ID>` | Workloads | (not provisioned yet) |

**Human access:** through IAM Identity Center (SSO). **CI:** GitHub Actions via OIDC (see `bootstrap/04-provisioning-access`).

AWS CLI profiles (`~/.aws/config`). One SSO session, one profile per account you run Terraform as:

```ini
[sso-session zeus]
sso_start_url = https://<YOUR_SSO_PORTAL>.awsapps.com/start
sso_region = eu-central-1
sso_registration_scopes = sso:account:access

[profile zeus-admin]
sso_session = zeus
sso_account_id = <ADMIN_ACCOUNT_ID>
sso_role_name = AdministratorAccess
region = eu-central-1

[profile zeus-shared]
sso_session = zeus
sso_account_id = <SHARED_ACCOUNT_ID>
sso_role_name = AdministratorAccess
region = eu-west-1

[profile zeus-dev]
sso_session = zeus
sso_account_id = <DEV_ACCOUNT_ID>
sso_role_name = AdministratorAccess
region = eu-west-1
```

Workloads and Terraform state run in **eu-west-1 (Ireland)**. Identity Center (SSO) stays in
eu-central-1, so `sso_region` and the `zeus-admin` profile keep it.

```bash
aws sso login --sso-session zeus           # one login covers every profile
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY  # static keys override profiles
aws sts get-caller-identity --profile zeus-dev  # check the account before every apply
```

---

## 🧰 Prerequisites

- Terraform ≥ 1.10, AWS CLI v2, kubectl, Helm
- IAM Identity Center enabled in the management account, with an admin user and the
  `AdministratorAccess` permission set created (step 2 looks them up; it does not create them)
- A `terraform.tfvars` in each bootstrap folder (gitignored; see each folder's `variables.tf`)

---

## 🚀 Run order

Each step depends on the one before it. All paths are under `infrastructure/`.

| # | Folder | Run as | Lands in | State | Status |
|---|--------|--------|----------|-------|--------|
| 1 | `bootstrap/01-organisation` | `zeus-admin` (provider `profile`) | admin | local | applied |
| 2 | `bootstrap/02-identity-center` | `zeus-admin` (provider `profile`) | admin | local | applied |
| 3 | `bootstrap/03-terraform-backend` | `zeus-admin` → assumes `OrganizationAccountAccessRole` | shared | local | applied |
| 4 | `bootstrap/04-provisioning-access` | `zeus-admin` → assumes `OrganizationAccountAccessRole` | shared, dev, staging, prod | local | applied |
| 5 | `environments/shared-services` | CI (`aws-terraform-apply.yml`, environment `shared-services`); locally `AWS_PROFILE=zeus-shared` | shared | S3 `shared-services/terraform.tfstate` | applied 2026-12-08 (ECR only) |
| 6 | `environments/dev` | CI (`aws-terraform-apply.yml`, environment `dev`); locally `AWS_PROFILE=zeus-dev` | dev | S3 `dev/terraform.tfstate` | applied 2026-12-08, unverified since |
| 7 | `environments/dev/argocd` | `AWS_PROFILE=zeus-dev` (local only: the EKS API allows only your IP) | dev | S3 `dev/argocd/terraform.tfstate` | not applied |

```bash
# Steps 1–4: the provider picks the zeus-admin profile itself
cd infrastructure/bootstrap/01-organisation && terraform init && terraform apply

export TF_STATE_BUCKET=zeus-tfstate-<SHARED_ACCOUNT_ID>   # steps 5–7: state bucket, not stored in git

# Steps 5–6: CI plans them on pull requests. Applying is a manual run of
# aws-terraform-apply.yml that waits for approval; merging applies nothing.
# Locally (needs a zeus-shared SSO profile for account <SHARED_ACCOUNT_ID>):
cd infrastructure/environments/shared-services && AWS_PROFILE=zeus-shared terraform init -backend-config="bucket=$TF_STATE_BUCKET" && AWS_PROFILE=zeus-shared terraform plan
cd infrastructure/environments/dev && AWS_PROFILE=zeus-dev terraform init -backend-config="bucket=$TF_STATE_BUCKET" && AWS_PROFILE=zeus-dev terraform plan

# Step 7: local only, after CI has built the cluster
cd infrastructure/environments/dev/argocd && AWS_PROFILE=zeus-dev terraform init -backend-config="bucket=$TF_STATE_BUCKET" && AWS_PROFILE=zeus-dev terraform apply -var "cluster_state_bucket=$TF_STATE_BUCKET"
```

After step 7, Argo CD syncs `charts/argocd/platform` (app-of-apps) and one Application per file in
`charts/argocd/apps/`. After that, merging to `main` deploys app changes; infrastructure always needs a manual run.

> ⚠️ **Local state.** Steps 1–4 keep `terraform.tfstate` in the folder (gitignored). Back it up
> before any move or cleanup; losing it means Terraform forgets the org and accounts.

> ⚠️ **Access notes:**
> - The state bucket lives in **shared**. Dev-account credentials (the CI apply and plan roles
>   `GitHubActionsTerraformApplyRole`, `GitHubActionsTerraformPlanRole` or `zeus-dev`) reach it only through the bucket policy in
>   `bootstrap/03-terraform-backend` (`state_access_accounts`). Add an account there before its first `init`.
> - GitHub OIDC providers and CI roles are owned by `bootstrap/04-provisioning-access` only.

---

## 🧹 Tear down

Reverse order. Destroy Argo CD first so its finalizers can clean up before the cluster goes:

```bash
export AWS_PROFILE=zeus-dev
cd infrastructure/environments/dev/argocd && terraform destroy -var "cluster_state_bucket=zeus-tfstate-<SHARED_ACCOUNT_ID>"
cd .. && terraform destroy
```

Leave steps 1–3 in place unless you are closing the organization.

---

## 🖥️ ArgoCD UI

Screenshots from an earlier staging deployment:

### 🔹 ArgoCD Dashboard (App of Apps)

![ArgoCD Dashboard](./docs/assets/staging-argocd-app.png)

---

### 🔹 Staging Payments Application View

![Payments App in Staging](./docs/assets/staging-payments-argocd-app.png)

---

## 📝 Notes

- Make sure your AWS vCPU limits can support the desired number of nodes (e.g. t3.medium).
- Default ArgoCD configs are set to run with minimal replicas and resources. Adjust accordingly based on cluster capacity.
- Pod scheduling issues may arise on underpowered nodes (e.g. t3.micro) due to ArgoCD controller resource limits.

---

Zeus is a reference platform. Review sizing, security and backups before using it in production.

