output "vpc_id" {
  description = "ID de la VPC de datos"
  value       = aws_vpc.data_vpc.id
}

output "private_subnet_ids" {
  description = "Lista de IDs de las subredes privadas"
  value       = values(aws_subnet.private_subnet)[*].id
}

output "s3_vpc_endpoint_id" {
  description = "ID del Gateway Endpoint de S3"
  value       = aws_vpc_endpoint.s3.id
}

output "private_route_table_id" {
  description = "ID de la tabla de rutas privada"
  value       = aws_route_table.private_rt.id
}
