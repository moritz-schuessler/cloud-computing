resource "aws_security_group" "alb" {
  name        = "${local.project_name}-${local.environment}-alb"
  description = "ALB ingress from the internet"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.project_name}-${local.environment}-alb"
  }
}

resource "aws_security_group" "backend" {
  name        = "${local.project_name}-${local.environment}-backend"
  description = "NestJS API from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "API from ALB"
    from_port       = 3001
    to_port         = 3001
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.project_name}-${local.environment}-backend"
  }
}

resource "aws_security_group" "postgres" {
  name        = "${local.project_name}-${local.environment}-postgres"
  description = "Postgres from backend"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Postgres from backend"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.project_name}-${local.environment}-postgres"
  }
}

resource "aws_security_group" "mqtt" {
  name        = "${local.project_name}-${local.environment}-mqtt"
  description = "Mosquitto from backend"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MQTT from backend"
    from_port       = 1883
    to_port         = 1883
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.project_name}-${local.environment}-mqtt"
  }
}
