output "api_url" {
  description = "URL base da API REST (VITE_API_URL)."
  value       = aws_api_gateway_stage.prod.invoke_url
}

output "cognito_user_pool_id" {
  description = "ID do user pool (VITE_COGNITO_USER_POOL_ID)."
  value       = aws_cognito_user_pool.this.id
}

output "cognito_user_pool_client_id" {
  description = "ID do app client web (VITE_COGNITO_CLIENT_ID)."
  value       = aws_cognito_user_pool_client.web.id
}

output "marketplace_table_name" {
  description = "Tabela DynamoDB do marketplace."
  value       = aws_dynamodb_table.marketplace.name
}

output "product_images_bucket_name" {
  description = "Bucket privado de imagens dos produtos."
  value       = aws_s3_bucket.product_images.bucket
}

output "order_events_queue_url" {
  description = "URL da fila de eventos de pedido."
  value       = aws_sqs_queue.order_events.url
}

output "order_events_dlq_url" {
  description = "URL da dead-letter queue de pedidos."
  value       = aws_sqs_queue.order_events_dlq.url
}

output "catalog_function_name" {
  description = "Lambda de catálogo (CATALOG_FUNCTION)."
  value       = aws_lambda_function.catalog_api.function_name
}

output "order_api_function_name" {
  description = "Lambda de pedidos (ORDER_API_FUNCTION)."
  value       = aws_lambda_function.order_api.function_name
}

output "order_processor_function_name" {
  description = "Lambda processadora (ORDER_PROCESSOR_FUNCTION)."
  value       = aws_lambda_function.order_processor.function_name
}
