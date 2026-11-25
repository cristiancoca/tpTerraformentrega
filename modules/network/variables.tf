variable "environment" {
  description = "Nombre del entorno (ej. dev, qa, prod)"
  type        = string
}

variable "aws_region" {
  description = "Región de AWS donde se desplegará la red"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR principal de la VPC"
  type        = string
}

variable "private_subnets" {
  description = "Mapa AZ => CIDR de cada subred privada (mínimo 2 AZ)"
  type        = map(string)

  validation {
    condition     = length(var.private_subnets) >= 2
    error_message = "Se requieren al menos 2 subredes privadas en AZ distintas."
  }
}

variable "tags" {
  description = "Etiquetas adicionales para los recursos del módulo"
  type        = map(string)
  default     = {}
}

