# MERP Services Infrastructure

Hybrid, high-availability infrastructure for **MERP Services** (`frontend`, `adminPortal`, and `backend`: `core-api`, `merp-worker`, `ai-service`): **Cloudflare Edge (WAF, Load Balancer, R2 Object Storage)** + **Multi-Node k3s Kubernetes on Contabo**.

## Structure

- `terraform/` — Cloudflare Edge (Strict TLS, WAF rate-limiting, cache rules, multi-origin Load Balancer) & Cloudflare R2 (`media`, `backups`)
- `ansible/` — Contabo node OS/kernel hardening (`ufw`, `fail2ban`, `sysctl`) and multi-node k3s cluster provisioning
- `k8s/` — Kubernetes manifests (`NetworkPolicy`, `Deployment`, `HPA`, `PodDisruptionBudget`, `Ingress`, `PrometheusRule`) with `staging`/`prod` Kustomize overlays
- `.github/workflows/` — Terraform CI/CD & automated GHCR build, Trivy gate, and zero-downtime `kubectl rollout`
- `scripts/` — `bootstrap-cluster.sh` and `smoke-test.sh`

## Usage

```bash
make dev-up                       # Start local pgvector, Redis, Meilisearch, MinIO & Mailpit
make cluster-provision            # Harden Contabo nodes & install k3s cluster
make fmt && make validate         # Format & validate Cloudflare Terraform
make k8s-render ENV=prod          # Preview production Kubernetes manifests
```
