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

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "alb_security_group_id" {
  type = string
}

variable "backend_security_group_id" {
  type = string
}

variable "app_instance_count" {
  type = number
}

variable "auth_secret" {
  type      = string
  sensitive = true
}

variable "postgres_password" {
  type      = string
  sensitive = true
}

variable "postgres_host" {
  type = string
}

variable "mqtt_endpoint" {
  type = string
}

variable "mqtt_broker_url" {
  type = string
}

variable "mqtt_certificate_pem" {
  type      = string
  sensitive = true
}

variable "mqtt_private_key" {
  type      = string
  sensitive = true
}

variable "web_url" {
  type = string
}

resource "aws_ecr_repository" "backend" {
  name         = "${var.project_name}-${var.environment}-backend"
  force_delete = true
}

resource "aws_lb" "backend" {
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group_id]
  subnets            = var.subnet_ids

  tags = {
    Name = "${var.project_name}-${var.environment}-alb"
  }
}

resource "aws_lb_target_group" "backend" {
  name     = "${var.project_name}-${var.environment}-backend"
  port     = 3001
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/api/stations"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-backend-tg"
  }
}

resource "aws_lb_listener" "backend" {
  load_balancer_arn = aws_lb.backend.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_iam_role" "backend" {
  name = "${var.project_name}-${var.environment}-backend-ec2"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "backend_ecr" {
  role       = aws_iam_role.backend.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "backend_ssm" {
  role       = aws_iam_role.backend.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "backend" {
  name = "${var.project_name}-${var.environment}-backend-ec2"
  role = aws_iam_role.backend.name
}

resource "aws_instance" "backend" {
  count = var.app_instance_count

  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.small"
  subnet_id              = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids = [var.backend_security_group_id]
  iam_instance_profile   = aws_iam_instance_profile.backend.name

  user_data = templatefile("${path.module}/templates/backend.sh.tftpl", {
    aws_region                = var.aws_region
    account_id                = var.account_id
    ecr_repository            = aws_ecr_repository.backend.name
    auth_secret               = var.auth_secret
    postgres_password         = var.postgres_password
    postgres_password_encoded = urlencode(var.postgres_password)
    postgres_host             = var.postgres_host
    mqtt_endpoint             = var.mqtt_endpoint
    mqtt_broker_url           = var.mqtt_broker_url
    mqtt_certificate_pem      = var.mqtt_certificate_pem
    mqtt_private_key          = var.mqtt_private_key
    web_url                   = var.web_url
    seed_on_create            = count.index == 0
  })

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-${var.environment}-backend-${count.index + 1}"
  }
}

resource "aws_lb_target_group_attachment" "backend" {
  count = var.app_instance_count

  target_group_arn = aws_lb_target_group.backend.arn
  target_id        = aws_instance.backend[count.index].id
  port             = 3001
}
