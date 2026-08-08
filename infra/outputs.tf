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
  value       = aws_s3_bucket.web.id
}

output "web_cloudfront_domain" {
  description = "CloudFront URL for the static frontend"
  value       = "https://${aws_cloudfront_distribution.web.domain_name}"
}

output "web_cloudfront_distribution_id" {
  description = "CloudFront distribution ID (for cache invalidation after deploy)"
  value       = aws_cloudfront_distribution.web.id
}
