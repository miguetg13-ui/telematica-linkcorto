# ─────────────────────────────────────────────────────────────
#  terraform/main.tf · LinkCorto · Infraestructura en AWS
#  Despliega: VPC default, Security Group, EC2 t2.micro
# ─────────────────────────────────────────────────────────────

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ── Proveedor AWS ──────────────────────────────────────────
provider "aws" {
  region = var.aws_region
  # Las credenciales se leen de las variables de entorno:
  # AWS_ACCESS_KEY_ID y AWS_SECRET_ACCESS_KEY
  # (configuradas en GitHub Actions Secrets)
}

# ── Data: AMI más reciente de Amazon Linux 2023 ───────────
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ── Security Group: permite HTTP (80) y SSH (22) ──────────
resource "aws_security_group" "linkcorto_sg" {
  name        = "linkcorto-sg"
  description = "Trafico permitido para LinkCorto"

  # HTTP público
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH para administración (restringe tu IP en producción real)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Todo el tráfico saliente permitido
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "linkcorto-sg"
    Project     = "telematica-final"
    Environment = "production"
  }
}

# ── Instancia EC2 ─────────────────────────────────────────
resource "aws_instance" "linkcorto_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.linkcorto_sg.id]

  # User data: script que se ejecuta al crear la instancia
  # Instala Docker, clona el repo y levanta los contenedores
  user_data = <<-EOF
    #!/bin/bash
    set -e
    yum update -y
    yum install -y docker git
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user

    # Instala docker-compose v2
    mkdir -p /usr/local/lib/docker/cli-plugins
    curl -SL "https://github.com/docker/compose/releases/download/v2.27.0/docker-compose-linux-x86_64" \
      -o /usr/local/lib/docker/cli-plugins/docker-compose
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

    # Clona el repositorio y levanta el servicio
    git clone ${var.repo_url} /opt/linkcorto
    cd /opt/linkcorto
    docker compose up -d --build
  EOF

  tags = {
    Name        = "linkcorto-server"
    Project     = "telematica-final"
    Environment = "production"
  }
}
