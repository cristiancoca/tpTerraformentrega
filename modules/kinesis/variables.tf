variable "name_prefix" {
  description = "Prefijo único para nombrar los recursos de streaming (ej. dev-dataplatform)"
  type        = string
}

variable "environment" {
  description = "Nombre del entorno (ej. dev, qa, prod)"
  type        = string
}

variable "shard_count" {
  description = "Cantidad de shards aprovisionados (2 MB/s throughput / 1 MB/s por shard = 2 shards)"
  type        = number
  default     = 2

  validation {
    condition     = var.shard_count >= 2
    error_message = "El stream debe tener al menos 2 shards aprovisionados."
  }
}

variable "retention_period" {
  description = "Período de retención de datos en horas (mínimo 24h)"
  type        = number
  default     = 24
}

variable "data_lake_bucket_arn" {
  description = "ARN del bucket S3 del Data Lake donde Firehose persistirá los datos crudos"
  type        = string
}

variable "buffering_size" {
  description = "Tamaño del buffer de Firehose en MB antes de escribir en S3"
  type        = number
  default     = 5
}

variable "buffering_interval" {
  description = "Intervalo de tiempo del buffer de Firehose en segundos antes de escribir en S3"
  type        = number
  default     = 60
}

variable "tags" {
  description = "Etiquetas adicionales para los recursos del módulo"
  type        = map(string)
  default     = {}
}
