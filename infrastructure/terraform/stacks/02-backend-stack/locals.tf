locals {
  name_prefix = "residencia-f06"
  account_id  = data.aws_caller_identity.current.account_id

  runtime_role_path              = "/residencia/runtime/"
  runtime_permissions_boundary   = "arn:aws:iam::${local.account_id}:policy/ResidenciaBackendRuntimeBoundary"
  product_images_bucket_name     = "${local.name_prefix}-images-${local.account_id}"
  lambda_artifacts_directory     = "${path.module}/../../../../backend/lambdas"
  lambda_log_retention_in_days   = 14
  order_queue_visibility_timeout = 90

  # Uma entrada por Lambda: nomes, roles e log groups derivam deste mapa.
  lambda_functions = {
    catalog_api     = "${local.name_prefix}-catalog-api"
    order_api       = "${local.name_prefix}-order-api"
    order_processor = "${local.name_prefix}-order-processor"
  }

  lambda_artifacts = {
    catalog_api     = "${local.lambda_artifacts_directory}/01-catalog-backend-api-lambda/catalog-backend-api-lambda.zip"
    order_api       = "${local.lambda_artifacts_directory}/02-order-backend-api-lambda/order-backend-api-lambda.zip"
    order_processor = "${local.lambda_artifacts_directory}/03-order-processor-lambda/order-processor-lambda.zip"
  }

  # Contrato da API REST: as sete operações de negócio.
  # arn_path é usado no source_arn da permissão de invocação ({id} vira *).
  api_operations = {
    list_products      = { resource = "products", http_method = "GET", function = "catalog_api", arn_path = "/products" }
    create_product     = { resource = "products", http_method = "POST", function = "catalog_api", arn_path = "/products" }
    update_product     = { resource = "product", http_method = "PUT", function = "catalog_api", arn_path = "/products/*" }
    delete_product     = { resource = "product", http_method = "DELETE", function = "catalog_api", arn_path = "/products/*" }
    list_buyer_orders  = { resource = "orders", http_method = "GET", function = "order_api", arn_path = "/orders" }
    create_order       = { resource = "orders", http_method = "POST", function = "order_api", arn_path = "/orders" }
    list_seller_orders = { resource = "seller_orders", http_method = "GET", function = "order_api", arn_path = "/seller/orders" }
  }

  api_resource_ids = {
    products      = aws_api_gateway_resource.products.id
    product       = aws_api_gateway_resource.product.id
    orders        = aws_api_gateway_resource.orders.id
    seller_orders = aws_api_gateway_resource.seller_orders.id
  }

  api_functions = {
    catalog_api = aws_lambda_function.catalog_api
    order_api   = aws_lambda_function.order_api
  }

  # Preflight: métodos permitidos por recurso, derivados do contrato.
  cors_allowed_methods = {
    for resource in distinct([for operation in local.api_operations : operation.resource]) :
    resource => join(",", concat(
      [for operation in local.api_operations : operation.http_method if operation.resource == resource],
      ["OPTIONS"],
    ))
  }

  cors_allowed_headers = "Content-Type,Authorization"

  # A SPA envia o ID token neste header.
  authorizer_identity_source = "method.request.header.Authorization"

  # Valores publicados pelo CORS. Ficam aqui para que o gatilho de redeploy
  # (apigateway.deployment.tf) use exatamente a mesma configuração aplicada.
  cors_preflight_request_templates = {
    "application/json" = jsonencode({ statusCode = 200 })
  }

  cors_preflight_response_parameters = {
    for resource, methods in local.cors_allowed_methods : resource => {
      "method.response.header.Access-Control-Allow-Origin"  = "'${var.allowed_origin}'"
      "method.response.header.Access-Control-Allow-Methods" = "'${methods}'"
      "method.response.header.Access-Control-Allow-Headers" = "'${local.cors_allowed_headers}'"
    }
  }

  cors_gateway_response_parameters = {
    for response_type in ["DEFAULT_4XX", "DEFAULT_5XX"] : response_type => {
      "gatewayresponse.header.Access-Control-Allow-Origin"  = "'${var.allowed_origin}'"
      "gatewayresponse.header.Access-Control-Allow-Headers" = "'${local.cors_allowed_headers}'"
    }
  }
}
