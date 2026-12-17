output "media_bucket_name" {
  value = cloudflare_r2_bucket.media.name
}

output "backups_bucket_name" {
  value = cloudflare_r2_bucket.backups.name
}

output "r2_s3_endpoint" {
  value = "https://${var.account_id}.r2.cloudflarestorage.com"
}
