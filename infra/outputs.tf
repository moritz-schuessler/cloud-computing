output "aws_account_id" {
  description = "AWS account ID (useful for naming the remote state bucket)"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "Configured AWS region"
  value       = local.aws_region
}

output "app_instance_count" {
  description = "Configured backend instance count for the scaling demo"
  value       = var.app_instance_count
}

output "web_bucket_name" {
  description = "S3 bucket for static web assets (sync apps/web/out/ here)"
  value       = module.web.bucket_name
}

output "web_cloudfront_domain" {
  description = "HTTPS URL for the app (custom domain when configured, otherwise CloudFront)"
  value       = module.web.cloudfront_domain
}

output "web_app_url" {
  description = "Same as web_cloudfront_domain"
  value       = module.web.cloudfront_domain
}

output "web_cloudfront_distribution_id" {
  description = "CloudFront distribution ID (for cache invalidation after deploy)"
  value       = module.web.cloudfront_distribution_id
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}

output "security_group_alb_id" {
  value = module.network.security_group_alb_id
}

output "security_group_backend_id" {
  value = module.network.security_group_backend_id
}

output "security_group_postgres_id" {
  value = module.network.security_group_postgres_id
}


output "postgres_host" {
  value = module.data.postgres_host
}


output "iot_endpoint" {
  value = module.iot.endpoint
}

output "iot_scanner_certificate_pem" {
  value     = module.iot.scanner_certificate_pem
  sensitive = true
}

output "iot_scanner_private_key" {
  value     = module.iot.scanner_private_key
  sensitive = true
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "ecr_repository_url" {
  value = module.compute.ecr_repository_url
}
