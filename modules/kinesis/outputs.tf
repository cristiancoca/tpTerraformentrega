output "kinesis_stream_name" {
  description = "Nombre del Kinesis Data Stream creado"
  value       = aws_kinesis_stream.ingestion_stream.name
}

output "kinesis_stream_arn" {
  description = "ARN del Kinesis Data Stream creado"
  value       = aws_kinesis_stream.ingestion_stream.arn
}

output "firehose_delivery_stream_name" {
  description = "Nombre del Kinesis Data Firehose Delivery Stream"
  value       = aws_kinesis_firehose_delivery_stream.s3_delivery_stream.name
}

output "firehose_role_arn" {
  description = "ARN del rol IAM utilizado por Firehose"
  value       = aws_iam_role.firehose_role.arn
}
