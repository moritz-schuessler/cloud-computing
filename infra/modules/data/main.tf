variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "postgres_security_group_id" {
  type = string
}

variable "mqtt_security_group_id" {
  type = string
}

variable "postgres_password" {
  type      = string
  sensitive = true
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "postgres" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.postgres_security_group_id]

  user_data = templatefile("${path.module}/templates/postgres.sh.tftpl", {
    postgres_password = var.postgres_password
  })

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-${var.environment}-postgres"
  }
}

resource "aws_instance" "mqtt" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.mqtt_security_group_id]

  user_data = file("${path.module}/templates/mqtt.sh")

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-${var.environment}-mqtt"
  }
}
