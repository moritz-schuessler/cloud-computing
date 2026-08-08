output "postgres_private_ip" {
  value = aws_instance.postgres.private_ip
}

output "mqtt_private_ip" {
  value = aws_instance.mqtt.private_ip
}
