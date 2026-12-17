ENV ?= staging

.PHONY: help fmt validate k8s-render cluster-provision dev-up dev-down smoke-test

help:
	@echo "MERP Hybrid Infrastructure Makefile (Cloudflare + Contabo k3s)"
	@echo "  make dev-up                       Start local Postgres, Redis, MinIO & Mailpit"
	@echo "  make dev-down                     Stop local developer backing services"
	@echo "  make fmt                          Format Terraform files"
	@echo "  make validate                     Validate Terraform environments"
	@echo "  make cluster-provision            Provision & harden Contabo k3s cluster via Ansible"
	@echo "  make k8s-render ENV=prod          Render Kustomize manifests for ENV (staging|prod)"
	@echo "  make smoke-test URL=...           Verify /api/health endpoint"

fmt:
	terraform fmt -recursive terraform/

validate:
	@for env in staging prod; do \
		echo "Validating $$env..."; \
		terraform -chdir=terraform/environments/$$env init -backend=false; \
		terraform -chdir=terraform/environments/$$env validate; \
	done

cluster-provision:
	ansible-playbook -i ansible/inventory/hosts.yml ansible/playbooks/site.yml

k8s-render:
	kubectl kustomize k8s/overlays/$(ENV)

smoke-test:
	./scripts/smoke-test.sh "$(URL)"

dev-up:
	docker compose -f docker-compose.dev.yml up -d

dev-down:
	docker compose -f docker-compose.dev.yml down
