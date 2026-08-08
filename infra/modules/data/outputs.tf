output "postgres_host" {
  value = aws_db_instance.postgres.address
}

output "mqtt_private_ip" {
  value = aws_instance.mqtt.private_ip
}
