# MERP Services — Cloud & DevOps Infrastructure

Production-grade AWS infrastructure, Terraform modules, containerization, and GitHub Actions CI/CD pipelines for the **MERP Services e-Learning Portal** and **MERP Web**.

## Architecture Overview

- **Compute:** Amazon ECS Fargate (serverless containers) behind an Application Load Balancer
- **CDN & Media Storage:** Amazon CloudFront + S3 (with Origin Access Control) + AWS WAFv2
- **Data Layer:** Amazon RDS PostgreSQL (Multi-AZ in `prod`) + ElastiCache Redis (encrypted in-transit & at-rest)
- **Networking:** Multi-AZ VPC with Public, Private App, and Private Data subnets + VPC Flow Logs
- **Security:** AWS Secrets Manager for DB/Redis credentials, keyless GitHub OIDC deployment roles
- **Observability:** CloudWatch Container Insights, ALB 5xx & p95 latency alarms, SNS alerts

## Repository Layout

- `terraform/bootstrap/` — S3 remote state bucket, DynamoDB lock table, and GitHub OIDC IAM role
- `terraform/modules/` — Reusable modules (`networking`, `security`, `ecr`, `ecs-cluster`, `ecs-service`, `rds`, `redis`, `cdn-storage`, `observability`)
- `terraform/stacks/merp-platform/` — Shared platform composition stack
- `terraform/environments/{dev,staging,prod}/` — Environment-specific sizing and isolation
- `docker/` — Production multi-stage `merp-web.Dockerfile` (Next.js standalone)
- `.github/workflows/` — `terraform-ci.yml`, `terraform-cd.yml`, `deploy-web.yml`, `deploy-api.yml`, `pr-preview.yml`
- `scripts/` — `bootstrap.sh` and `smoke-test.sh`

## Quick Start

1. **Bootstrap AWS Remote State & OIDC (one-time):**
   ```bash
   chmod +x scripts/*.sh
   ./scripts/bootstrap.sh <AWS_ACCOUNT_ID>
   ```
2. **Configure GitHub Actions Secrets & Variables:**
   - Secret: `AWS_DEPLOY_ROLE_ARN`
   - Variables: `TF_STATE_BUCKET`, `TF_LOCK_TABLE`, `MERP_WEB_REPO`
3. **Requirements for `MERP Web`:**
   - Enable `output: "standalone"` in `next.config.*`
   - Expose a `/api/health` route returning HTTP 200
