# O Terraform publica o código a partir dos ZIPs locais gerados por backend/package.sh.
# Um ZIP reconstruído muda o hash e gera atualização de código no próximo plan.

resource "aws_lambda_function" "catalog_api" {
  function_name    = local.lambda_functions.catalog_api
  role             = aws_iam_role.lambda["catalog_api"].arn
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  handler          = "index.handler"
  filename         = local.lambda_artifacts.catalog_api
  source_code_hash = filebase64sha256(local.lambda_artifacts.catalog_api)
  memory_size      = 256
  timeout          = 15

  environment {
    variables = {
      DATA_SOURCE              = "dynamodb"
      MARKETPLACE_TABLE_NAME   = aws_dynamodb_table.marketplace.name
      PRODUCT_IMAGES_BUCKET    = aws_s3_bucket.product_images.bucket
      UPLOAD_URL_TTL_SECONDS   = "900"
      DOWNLOAD_URL_TTL_SECONDS = "3600"
      ALLOWED_ORIGIN           = var.allowed_origin
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy.catalog_api,
  ]
}

resource "aws_lambda_function" "order_api" {
  function_name    = local.lambda_functions.order_api
  role             = aws_iam_role.lambda["order_api"].arn
  runtime          = "dotnet8" # Mantido por decisão da revisão; migração para dotnet10 tratada à parte.
  architectures    = ["arm64"]
  handler          = "Residencia.Foundation.Orders::Residencia.Foundation.Orders.Function::FunctionHandler"
  filename         = local.lambda_artifacts.order_api
  source_code_hash = filebase64sha256(local.lambda_artifacts.order_api)
  memory_size      = 256
  timeout          = 15

  environment {
    variables = {
      DATA_SOURCE            = "dynamodb"
      MARKETPLACE_TABLE_NAME = aws_dynamodb_table.marketplace.name
      ORDER_QUEUE_URL        = aws_sqs_queue.order_events.url
      ALLOWED_ORIGIN         = var.allowed_origin
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy.order_api,
  ]
}

resource "aws_lambda_function" "order_processor" {
  function_name    = local.lambda_functions.order_processor
  role             = aws_iam_role.lambda["order_processor"].arn
  runtime          = "nodejs24.x"
  architectures    = ["arm64"]
  handler          = "index.handler"
  filename         = local.lambda_artifacts.order_processor
  source_code_hash = filebase64sha256(local.lambda_artifacts.order_processor)
  memory_size      = 256
  timeout          = 15

  environment {
    variables = {
      DATA_SOURCE            = "dynamodb"
      MARKETPLACE_TABLE_NAME = aws_dynamodb_table.marketplace.name
    }
  }

  tracing_config {
    mode = "Active"
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy.order_processor,
  ]
}
