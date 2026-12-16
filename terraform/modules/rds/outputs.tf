output "identifier" {
  value = aws_db_instance.this.identifier
}

output "endpoint" {
  value = aws_db_instance.this.endpoint
}

output "secret_arn" {
  value = aws_secretsmanager_secret.db.arn
}

output "database_url_secret_arn" {
  value = "${aws_secretsmanager_secret.db.arn}:url::"
}
