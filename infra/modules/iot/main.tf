variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "account_id" {
  type = string
}

locals {
  client_arn      = "arn:aws:iot:${var.aws_region}:${var.account_id}:client/*"
  topic_arn       = "arn:aws:iot:${var.aws_region}:${var.account_id}:topic/firetrucks/*"
  topicfilter_arn = "arn:aws:iot:${var.aws_region}:${var.account_id}:topicfilter/firetrucks/*"
}

data "aws_iot_endpoint" "main" {
  endpoint_type = "iot:Data-ATS"
}

resource "aws_iot_thing" "backend" {
  name = "${var.project_name}-${var.environment}-backend"
}

resource "aws_iot_certificate" "backend" {
  active = true
}

resource "aws_iot_policy" "backend" {
  name = "${var.project_name}-${var.environment}-backend"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = local.client_arn
      },
      {
        Effect   = "Allow"
        Action   = "iot:Subscribe"
        Resource = local.topicfilter_arn
      },
      {
        Effect   = "Allow"
        Action   = "iot:Receive"
        Resource = local.topic_arn
      }
    ]
  })
}

resource "aws_iot_policy_attachment" "backend" {
  policy = aws_iot_policy.backend.name
  target = aws_iot_certificate.backend.arn
}

resource "aws_iot_thing_principal_attachment" "backend" {
  thing     = aws_iot_thing.backend.name
  principal = aws_iot_certificate.backend.arn
}

resource "aws_iot_thing" "scanner" {
  name = "${var.project_name}-${var.environment}-scanner"
}

resource "aws_iot_certificate" "scanner" {
  active = true
}

resource "aws_iot_policy" "scanner" {
  name = "${var.project_name}-${var.environment}-scanner"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = local.client_arn
      },
      {
        Effect   = "Allow"
        Action   = "iot:Publish"
        Resource = local.topic_arn
      }
    ]
  })
}

resource "aws_iot_policy_attachment" "scanner" {
  policy = aws_iot_policy.scanner.name
  target = aws_iot_certificate.scanner.arn
}

resource "aws_iot_thing_principal_attachment" "scanner" {
  thing     = aws_iot_thing.scanner.name
  principal = aws_iot_certificate.scanner.arn
}
