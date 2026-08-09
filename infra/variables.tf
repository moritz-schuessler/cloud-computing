variable "app_instance_count" {
  description = "Number of backend EC2 instances behind the ALB (scaling demo: 1, 3, 5, ...)"
  type        = number
  default     = 1

  validation {
    condition     = var.app_instance_count >= 1 && var.app_instance_count <= 10
    error_message = "app_instance_count must be between 1 and 10."
  }
}

variable "auth_secret" {
  description = "JWT/session secret for the NestJS backend"
  type        = string
  sensitive   = true
}

variable "postgres_password" {
  description = "Password for the Postgres database"
  type        = string
  sensitive   = true
}

variable "web_domain" {
  description = "Public app URL host, e.g. cloud-computing.moritzschuessler.dev (empty = CloudFront default domain)"
  type        = string
  default     = ""
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for the domain that hosts web_domain"
  type        = string
  default     = ""
}

variable "cloudflare_zone_name" {
  description = "Cloudflare zone name, e.g. moritzschuessler.dev"
  type        = string
  default     = ""
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token with Zone DNS Edit"
  type        = string
  sensitive   = true
  default     = ""
}
