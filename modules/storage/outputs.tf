output "data_lake_bucket_id" {
  description = "Nombre/ID del bucket del Data Lake"
  value       = aws_s3_bucket.data_lake.id
}

output "data_lake_bucket_arn" {
  description = "ARN del bucket del Data Lake"
  value       = aws_s3_bucket.data_lake.arn
}
