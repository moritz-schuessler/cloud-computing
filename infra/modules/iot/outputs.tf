output "endpoint" {
  value = data.aws_iot_endpoint.main.endpoint_address
}

output "broker_url" {
  value = "mqtts://${data.aws_iot_endpoint.main.endpoint_address}:8883"
}

output "backend_certificate_pem" {
  value     = aws_iot_certificate.backend.certificate_pem
  sensitive = true
}

output "backend_private_key" {
  value     = aws_iot_certificate.backend.private_key
  sensitive = true
}

output "scanner_certificate_pem" {
  value     = aws_iot_certificate.scanner.certificate_pem
  sensitive = true
}

output "scanner_private_key" {
  value     = aws_iot_certificate.scanner.private_key
  sensitive = true
}
