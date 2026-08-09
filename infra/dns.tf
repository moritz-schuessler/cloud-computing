resource "cloudflare_record" "web" {
  count = local.custom_domain_enabled ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = local.cloudflare_record_name
  type    = "CNAME"
  content = module.web.cloudfront_domain_name
  ttl     = 300
  proxied = false
}
