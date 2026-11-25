variable "name_prefix" {
  description = "Prefijo para nombrar el bucket S3 (ej. dev-miempresa)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,50}$", var.name_prefix))
    error_message = "El name_prefix debe contener solo minúsculas, números y guiones, y empezar con letra o número."
  }
}

variable "vpc_id" {
  description = "ID de la VPC autorizada para acceder a los datos del bucket"
  type        = string
}

variable "force_destroy" {
  description = "Permite destruir el bucket aunque contenga objetos (usar true solo en dev/pruebas)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Etiquetas adicionales para los recursos del módulo"
  type        = map(string)
  default     = {}
}

