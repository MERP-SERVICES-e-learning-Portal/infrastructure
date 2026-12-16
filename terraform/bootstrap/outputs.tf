output "state_bucket_name" {
  description = "S3 bucket name for Terraform remote state"
  value       = aws_s3_bucket.tf_state.id
}

output "lock_table_name" {
  description = "DynamoDB table name for Terraform state locking"
  value       = aws_dynamodb_table.tf_locks.name
}

output "github_actions_role_arn" {
  description = "IAM Role ARN to configure as AWS_DEPLOY_ROLE_ARN in GitHub Actions"
  value       = aws_iam_role.github_actions.arn
}
