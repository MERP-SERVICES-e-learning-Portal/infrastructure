#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
AWS_ACCOUNT_ID="${1:-$(aws sts get-caller-identity --query Account --output text)}"

echo "Bootstrapping MERP Terraform state & GitHub OIDC for account ${AWS_ACCOUNT_ID} in ${AWS_REGION}..."

terraform -chdir=terraform/bootstrap init
terraform -chdir=terraform/bootstrap apply \
  -var="aws_account_id=${AWS_ACCOUNT_ID}" \
  -var="aws_region=${AWS_REGION}"

echo ""
echo "Bootstrap complete! Configure these GitHub repository variables/secrets:"
echo "  TF_STATE_BUCKET     = $(terraform -chdir=terraform/bootstrap output -raw state_bucket_name)"
echo "  TF_LOCK_TABLE       = $(terraform -chdir=terraform/bootstrap output -raw lock_table_name)"
echo "  AWS_DEPLOY_ROLE_ARN = $(terraform -chdir=terraform/bootstrap output -raw github_actions_role_arn)"
