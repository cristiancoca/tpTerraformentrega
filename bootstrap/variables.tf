variable "aws_region" {
  description = "Región de AWS / LocalStack donde se creará el backend"
  type        = string
  default     = "us-east-1"
}

variable "endpoint" {
  description = "Endpoint de LocalStack"
  type        = string
  default     = "http://localhost:4566"
}

variable "state_bucket_name" {
  description = "Nombre del bucket S3 para almacenar los archivos .tfstate"
  type        = string
  default     = "data-platform-tf-state-2026"
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB para el bloqueo de estado (state locking)"
  type        = string
  default     = "data-platform-tf-locks"
}
