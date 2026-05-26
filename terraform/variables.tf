# ─────────────────────────────────────────────────────────────
#  terraform/variables.tf · Variables configurables
# ─────────────────────────────────────────────────────────────

variable "aws_region" {
  description = "Región de AWS donde se despliega la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo de instancia EC2 (t2.micro está en el free tier)"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Nombre del Key Pair de AWS para acceso SSH (debes crearlo en la consola)"
  type        = string
  default     = "linkcorto-key"
}

variable "repo_url" {
  description = "URL del repositorio GitHub del proyecto"
  type        = string
  default     = "https://github.com/miguetg13-ui/telematica-linkcorto.git"
}
