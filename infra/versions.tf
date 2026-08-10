terraform {
  required_version = ">= 1.10.0"

  backend "s3" {}

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = local.aws_region

  default_tags {
    tags = {
      Project     = local.project_name
      ManagedBy   = "terraform"
      Environment = local.environment
    }
  }
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = local.project_name
      ManagedBy   = "terraform"
      Environment = local.environment
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}
