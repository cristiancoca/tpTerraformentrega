output "state_bucket_name" {
  description = "Nombre del bucket S3 creado para el backend remoto"
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN del bucket S3 del backend remoto"
  value       = aws_s3_bucket.terraform_state.arn
}

output "dynamodb_table_name" {
  description = "Nombre de la tabla DynamoDB para state locking"
  value       = aws_dynamodb_table.terraform_locks.name
}
