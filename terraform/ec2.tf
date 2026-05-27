resource "aws_security_group" "n8n_production_sg" {
  name        = "n8n-production-secure-sg"
  description = "Allow SSH, HTTP, and HTTPS traffic"

  ingress {
    description = "SSH administration"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP for encrypt validation and redirection"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Secure HTTPS production traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "n8n_server" {
  ami           = "ami-0c7217cdde317cfec"
  instance_type = "t3.small"
  
  security_groups = [aws_security_group.n8n_production_sg.name]
  key_name        = "n8n-personal-key-pair"

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = false
  }

  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update -y
              sudo apt-get install -y docker.io docker-compose
              sudo systemctl start docker
              sudo systemctl enable docker

              mkdir -p /home/ubuntu/n8n-deployment
              cd /home/ubuntu/n8n-deployment

              # Inject the docker-compose schema
              cat <<'INNER_EOF' > docker-compose.yml
              ${file("${path.module}/../docker-compose.yaml")}
              INNER_EOF

              # Dynamically build runtime environment variables
              cat <<'ENV_EOF' > .env
              DOMAIN_NAME=${var.subdomain_name}
              SSL_EMAIL=${var.ssl_email}
              N8N_HOST=${var.subdomain_name}
              WEBHOOK_URL=https://${var.subdomain_name}/
              ENV_EOF

              # Initialize containers with explicit environment context
              sudo docker-compose --env-file .env up -d
              EOF

  tags = {
    Name = "n8n-production-automation-server"
  }
}

resource "aws_eip" "n8n_static_ip" {
  instance = aws_instance.n8n_server.id
  domain   = "vpc"

  tags = {
    Name = "n8n-static-ip"
  }
}