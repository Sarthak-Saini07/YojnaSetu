output "app_server_public_ip" {
  description = "Public IP address of YojnaSetu-App-Server"
  value       = aws_instance.app_server.public_ip
}

output "ops_server_public_ip" {
  description = "Public IP address of YojnaSetu-Ops-Server"
  value       = aws_instance.ops_server.public_ip
}

