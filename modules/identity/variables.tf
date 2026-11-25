variable "name_prefix" {
  description = "Prefijo para nombrar los recursos IAM (ej. dev-data)"
  type        = string
}

variable "data_bucket_arn" {
  description = "ARN del bucket donde escribe el procesamiento"
  type        = string

  validation {
    condition     = can(regex("^arn:aws:s3:::[a-z0-9.-]+$", var.data_bucket_arn))
    error_message = "Debe ser un ARN válido de bucket S3 (ej. arn:aws:s3:::mi-bucket)."
  }
}

variable "allowed_prefix" {
  description = "Prefijo (sin barra inicial) al que se limita el acceso, p. ej. silver/"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9_-]+/$", var.allowed_prefix))
    error_message = "allowed_prefix debe terminar en '/' y no empezar con '/', p. ej. silver/."
  }
}

variable "tags" {
  description = "Etiquetas adicionales para los recursos del módulo"
  type        = map(string)
  default     = {}
}

