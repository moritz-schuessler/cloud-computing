output "bucket_name" {
  value = aws_s3_bucket.web.id
}

output "cloudfront_domain" {
  value = local.custom_domain_enabled ? "https://${var.web_domain}" : "https://${aws_cloudfront_distribution.web.domain_name}"
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.web.domain_name
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.web.id
}
