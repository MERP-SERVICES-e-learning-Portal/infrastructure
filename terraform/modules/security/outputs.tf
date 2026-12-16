output "kms_key_arn" {
  value = aws_kms_key.platform.arn
}

output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  value = aws_security_group.ecs.id
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}

output "redis_security_group_id" {
  value = aws_security_group.redis.id
}

output "waf_acl_arn" {
  value = try(aws_wafv2_web_acl.alb[0].arn, null)
}
