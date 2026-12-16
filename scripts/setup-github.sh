#!/usr/bin/env bash
set -euo pipefail

REPO="${1:-MERP-SERVICES-e-learning-Portal/infrastructure}"

echo "Configuring GitHub Environments, Secrets, and Variables for ${REPO}..."

for env in dev staging prod; do
  echo "Creating environment: ${env}"
  gh api --method PUT "repos/${REPO}/environments/${env}" >/dev/null
done

TF_STATE_BUCKET=$(terraform -chdir=terraform/bootstrap output -raw state_bucket_name)
TF_LOCK_TABLE=$(terraform -chdir=terraform/bootstrap output -raw lock_table_name)
AWS_DEPLOY_ROLE_ARN=$(terraform -chdir=terraform/bootstrap output -raw github_actions_role_arn)

gh variable set TF_STATE_BUCKET --repo "${REPO}" --body "${TF_STATE_BUCKET}"
gh variable set TF_LOCK_TABLE --repo "${REPO}" --body "${TF_LOCK_TABLE}"
gh secret set AWS_DEPLOY_ROLE_ARN --repo "${REPO}" --body "${AWS_DEPLOY_ROLE_ARN}"

echo "Done! GitHub environments (dev, staging, prod), variables, and secrets are configured."
