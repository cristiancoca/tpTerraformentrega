output "vpc_id" {
  description = "ID de la VPC creada"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "IDs de las subredes privadas"
  value       = module.network.private_subnet_ids
}

output "data_lake_bucket_id" {
  description = "Nombre del bucket del Data Lake"
  value       = module.storage.data_lake_bucket_id
}

output "data_processing_role_arn" {
  description = "ARN del rol de procesamiento (Lambda/Flink)"
  value       = module.identity.data_processing_role_arn
}

output "control_plane_audit_role_arn" {
  description = "ARN del rol de auditoría de solo lectura"
  value       = module.identity.control_plane_audit_role_arn
}

output "kinesis_stream_name" {
  description = "Nombre del Kinesis Data Stream de ingesta"
  value       = module.kinesis.kinesis_stream_name
}

output "firehose_delivery_stream_name" {
  description = "Nombre del delivery stream de Kinesis Data Firehose"
  value       = module.kinesis.firehose_delivery_stream_name
}



