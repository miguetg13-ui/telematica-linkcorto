# ─────────────────────────────────────────────────────────────
#  terraform/outputs.tf · Valores de salida tras el despliegue
# ─────────────────────────────────────────────────────────────

output "server_public_ip" {
  description = "IP pública de la instancia EC2"
  value       = aws_instance.linkcorto_server.public_ip
}

output "server_public_dns" {
  description = "DNS público de la instancia EC2"
  value       = aws_instance.linkcorto_server.public_dns
}

output "app_url" {
  description = "URL para acceder a la aplicación"
  value       = "http://${aws_instance.linkcorto_server.public_ip}"
}

output "ssh_command" {
  description = "Comando SSH para conectarse al servidor"
  value       = "ssh -i ${var.key_name}.pem ec2-user@${aws_instance.linkcorto_server.public_ip}"
}
