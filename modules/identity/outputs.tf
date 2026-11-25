output "data_processing_role_arn" {
  description = "ARN del rol IAM para procesamiento de datos (Lambda/Flink)"
  value       = aws_iam_role.data_processing_role.arn
}

output "data_processing_role_name" {
  description = "Nombre del rol IAM para procesamiento de datos"
  value       = aws_iam_role.data_processing_role.name
}

output "control_plane_audit_role_arn" {
  description = "ARN del rol IAM de solo lectura para auditoría del plano de control"
  value       = aws_iam_role.control_plane_audit_role.arn
}

output "control_plane_audit_role_name" {
  description = "Nombre del rol IAM de solo lectura para auditoría"
  value       = aws_iam_role.control_plane_audit_role.name
}
