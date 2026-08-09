locals {
  aws_region   = "eu-central-1"
  project_name = "alarm-monitor"
  environment  = "dev"

  custom_domain_enabled  = var.web_domain != "" && var.cloudflare_zone_id != "" && var.cloudflare_zone_name != ""
  cloudflare_record_name = local.custom_domain_enabled ? element(split(".", var.web_domain), 0) : ""
}

data "aws_caller_identity" "current" {}

module "dns" {
  count  = local.custom_domain_enabled ? 1 : 0
  source = "./modules/dns"

  domain_name          = var.web_domain
  cloudflare_zone_id   = var.cloudflare_zone_id
  cloudflare_zone_name = var.cloudflare_zone_name

  providers = {
    aws.us_east_1 = aws.us_east_1
  }
}

module "web" {
  source = "./modules/web"

  project_name        = local.project_name
  environment         = local.environment
  account_id          = data.aws_caller_identity.current.account_id
  alb_domain_name     = module.compute.alb_dns_name
  web_domain          = var.web_domain
  acm_certificate_arn = local.custom_domain_enabled ? module.dns[0].certificate_arn : ""
}

module "network" {
  source = "./modules/network"

  project_name = local.project_name
  environment  = local.environment
}

module "data" {
  source = "./modules/data"

  project_name               = local.project_name
  environment                = local.environment
  subnet_ids                 = module.network.public_subnet_ids
  postgres_security_group_id = module.network.security_group_postgres_id
  postgres_password          = var.postgres_password
}

module "iot" {
  source = "./modules/iot"

  project_name = local.project_name
  environment  = local.environment
  aws_region   = local.aws_region
  account_id   = data.aws_caller_identity.current.account_id
}

module "compute" {
  source = "./modules/compute"

  project_name              = local.project_name
  environment               = local.environment
  aws_region                = local.aws_region
  account_id                = data.aws_caller_identity.current.account_id
  vpc_id                    = module.network.vpc_id
  subnet_ids                = module.network.public_subnet_ids
  alb_security_group_id     = module.network.security_group_alb_id
  backend_security_group_id = module.network.security_group_backend_id
  app_instance_count        = var.app_instance_count
  auth_secret               = var.auth_secret
  postgres_password         = var.postgres_password
  postgres_host             = module.data.postgres_host
  mqtt_endpoint             = module.iot.endpoint
  mqtt_broker_url           = module.iot.broker_url
  mqtt_certificate_pem      = module.iot.backend_certificate_pem
  mqtt_private_key          = module.iot.backend_private_key
  web_url                   = module.web.cloudfront_domain
}

moved {
  from = aws_s3_bucket.web
  to   = module.web.aws_s3_bucket.web
}

moved {
  from = aws_s3_bucket_public_access_block.web
  to   = module.web.aws_s3_bucket_public_access_block.web
}

moved {
  from = aws_cloudfront_origin_access_control.web
  to   = module.web.aws_cloudfront_origin_access_control.web
}

moved {
  from = aws_cloudfront_distribution.web
  to   = module.web.aws_cloudfront_distribution.web
}

moved {
  from = aws_s3_bucket_policy.web
  to   = module.web.aws_s3_bucket_policy.web
}

moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.main
}

moved {
  from = aws_internet_gateway.main
  to   = module.network.aws_internet_gateway.main
}

moved {
  from = aws_subnet.public[0]
  to   = module.network.aws_subnet.public[0]
}

moved {
  from = aws_subnet.public[1]
  to   = module.network.aws_subnet.public[1]
}

moved {
  from = aws_route_table.public
  to   = module.network.aws_route_table.public
}

moved {
  from = aws_route_table_association.public[0]
  to   = module.network.aws_route_table_association.public[0]
}

moved {
  from = aws_route_table_association.public[1]
  to   = module.network.aws_route_table_association.public[1]
}

moved {
  from = aws_security_group.alb
  to   = module.network.aws_security_group.alb
}

moved {
  from = aws_security_group.backend
  to   = module.network.aws_security_group.backend
}

moved {
  from = aws_security_group.postgres
  to   = module.network.aws_security_group.postgres
}

