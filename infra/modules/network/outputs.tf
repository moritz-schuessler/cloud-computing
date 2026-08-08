output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "security_group_alb_id" {
  value = aws_security_group.alb.id
}

output "security_group_backend_id" {
  value = aws_security_group.backend.id
}

output "security_group_postgres_id" {
  value = aws_security_group.postgres.id
}

output "security_group_mqtt_id" {
  value = aws_security_group.mqtt.id
}
