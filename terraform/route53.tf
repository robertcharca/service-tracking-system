data "aws_route53_zone" "primary" {
  name         = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "n8n_dns_record" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = var.subdomain_name
  type    = "A"
  ttl     = 300
  records = [aws_eip.n8n_static_ip.public_ip] 
}