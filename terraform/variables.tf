variable "domain_name" {
  type        = string
  description = "The domain you bought in Route 53"
  default     = "robsprojects.fyi"
}

variable "subdomain_name" {
  type        = string
  description = "The explicit subdomain assigned to n8n"
  default     = "n8n.robsprojects.fyi"
}

variable "ssl_email" {
  type        = string
  description = "Email for Let's Encrypt renewal updates"
  default     = "trevoraobac@gmail.com"
}