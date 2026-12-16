variable "project_name" {
  description = "Project prefix for bootstrap resources"
  type        = string
  default     = "merp"
}

variable "aws_region" {
  description = "Primary AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "github_org" {
  description = "GitHub organization or owner name"
  type        = string
  default     = "MERP-SERVICES-e-learning-Portal"
}

variable "github_repositories" {
  description = "List of GitHub repository names allowed to assume the OIDC deploy role"
  type        = list(string)
  default     = ["infrastructure", "backend", "merp-web", "MERP-Web"]
}
