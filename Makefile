ENV ?= dev
AWS_REGION ?= us-east-1

.PHONY: help fmt validate lint init plan apply bootstrap smoke-test

help:
	@echo "MERP Infrastructure Makefile"
	@echo "  make fmt                  Format all Terraform files"
	@echo "  make validate             Validate all Terraform environments"
	@echo "  make lint                 Run tflint across terraform/"
	@echo "  make bootstrap            Run one-time AWS state & OIDC bootstrap"
	@echo "  make plan ENV=dev         Run terraform plan for ENV (dev|staging|prod)"
	@echo "  make apply ENV=dev        Run terraform apply for ENV (dev|staging|prod)"
	@echo "  make smoke-test URL=...   Verify /api/health endpoint"

fmt:
	terraform fmt -recursive terraform/

validate:
	@for env in dev staging prod; do \
		echo "Validating $$env..."; \
		terraform -chdir=terraform/environments/$$env init -backend=false; \
		terraform -chdir=terraform/environments/$$env validate; \
	done

lint:
	tflint --init
	tflint --recursive terraform/

bootstrap:
	./scripts/bootstrap.sh

init:
	terraform -chdir=terraform/environments/$(ENV) init \
		-backend-config="bucket=$(TF_STATE_BUCKET)" \
		-backend-config="key=$(ENV)/terraform.tfstate" \
		-backend-config="region=$(AWS_REGION)" \
		-backend-config="dynamodb_table=$(TF_LOCK_TABLE)" \
		-backend-config="encrypt=true"

plan: init
	terraform -chdir=terraform/environments/$(ENV) plan

apply: init
	terraform -chdir=terraform/environments/$(ENV) apply

smoke-test:
	./scripts/smoke-test.sh "$(URL)"
