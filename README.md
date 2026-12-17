# MERP Services Infrastructure

Hybrid, high-availability infrastructure for **MERP Services** (`merp-web`, `backend`, and `merp-worker`): **Cloudflare Edge (WAF, Load Balancer, R2 Object Storage)** + **Multi-Node k3s Kubernetes on Contabo**.

## Structure

- `terraform/` — Cloudflare Edge (Strict TLS, WAF rate-limiting, cache rules, multi-origin Load Balancer) & Cloudflare R2 (`media`, `backups`)
- `ansible/` — Contabo node OS/kernel hardening (`ufw`, `fail2ban`, `sysctl`) and multi-node k3s cluster provisioning
- `k8s/` — Kubernetes manifests (`NetworkPolicy`, `Deployment`, `HPA`, `PodDisruptionBudget`, `Ingress`, `PrometheusRule`) with `staging`/`prod` Kustomize overlays
- `docker/` — Production multi-stage Dockerfiles (`merp-web.Dockerfile`, `merp-api.Dockerfile`, `merp-worker.Dockerfile`)
- `.github/workflows/` — Terraform CI & automated GHCR build, Trivy gate, and zero-downtime `kubectl rollout`
- `scripts/` — `smoke-test.sh`

## Usage

```bash
make cluster-provision            # Harden Contabo nodes & install k3s cluster
make fmt && make validate         # Format & validate Cloudflare Terraform
make k8s-render ENV=prod          # Preview production Kubernetes manifests
```
