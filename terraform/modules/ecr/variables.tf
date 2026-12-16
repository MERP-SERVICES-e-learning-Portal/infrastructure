variable "name_prefix" {
  description = "Resource naming prefix"
  type        = string
}

variable "repositories" {
  description = "List of ECR repository suffixes"
  type        = list(string)
  default     = ["merp-web", "merp-api"]
}

variable "image_tag_mutability" {
  description = "IMMUTABLE or MUTABLE"
  type        = string
  default     = "IMMUTABLE"
}

variable "max_image_count" {
  description = "Maximum number of tagged images to retain"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}
