variable "environment" {
  description = "Nombre del entorno"
  type        = string
}

variable "project_prefix" {
  description = "Prefijo único para nombrar recursos del entorno (ej. dev-dataplatform)"
  type        = string
}

variable "aws_region" {
  description = "Región de AWS / LocalStack"
  type        = string
}

variable "endpoint" {
  description = "Endpoint de LocalStack"
  type        = string
  default     = "http://localhost:4566"
}

variable "vpc_cidr" {
  description = "CIDR principal de la VPC"
  type        = string
}

variable "private_subnets" {
  description = "Mapa AZ => CIDR de cada subred privada"
  type        = map(string)
}

variable "allowed_s3_prefix" {
  description = "Prefijo dentro del Data Lake al que accede el rol de procesamiento"
  type        = string
}

