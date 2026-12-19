# Implemente os outputs state_s3_bucket_id e state_s3_bucket_region do roteiro.
# A frontend stack usará esses valores no backend.tf, depois do apply desta stack.

output "state_bucket_name" {
  description = "Nome do bucket que guarda os states"
  value       = aws_s3_bucket.state.bucket
}

output "state_bucket_region" {
  description = "Regiao"
  value       = "us-east-1"
}
