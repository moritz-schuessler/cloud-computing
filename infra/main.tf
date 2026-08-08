locals {
  aws_region   = "eu-central-1"
  project_name = "alarm-monitor"
  environment  = "dev"
}

data "aws_caller_identity" "current" {}
