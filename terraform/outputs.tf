output "n8n_secure_access_url" {
  value       = "https://${var.domain_name}"
  description = "The official secure URL to access your n8n engine dashboard"
}

output "permanent_elastic_ip" {
  value       = aws_eip.n8n_static_ip.public_ip
  description = "Your fixed server IP address"
}