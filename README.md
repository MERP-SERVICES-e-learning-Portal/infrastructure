# MERP Services Infrastructure

AWS cloud infrastructure, containerization, and CI/CD pipelines for **MERP Services** (`merp-web` & `backend`).

## Structure

- `terraform/bootstrap/` — S3 remote state, DynamoDB locking, and GitHub OIDC IAM role
- `terraform/modules/` — `networking`, `security`, `ecr`, `ecs-cluster`, `ecs-service`, `rds`, `redis`, `cdn-storage`, `observability`
- `terraform/stacks/merp-platform/` — Shared platform composition stack
- `terraform/environments/{dev,staging,prod}/` — Environment configurations
- `docker/` — Production Dockerfiles (`merp-web.Dockerfile`, `merp-api.Dockerfile`)
- `.github/workflows/` — Terraform CI/CD, ECS deploy pipelines, and PR previews
- `scripts/` — `bootstrap.sh`, `setup-github.sh`, `smoke-test.sh`

## Usage

```bash
make bootstrap                 # One-time AWS state & OIDC setup
./scripts/setup-github.sh      # Configure GitHub environments, secrets & vars
make plan ENV=dev              # Plan infrastructure changes
make apply ENV=dev             # Apply infrastructure changes
make fmt && make validate      # Format & validate Terraform
```
