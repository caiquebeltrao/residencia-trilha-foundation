# Policies inline específicas por função, derivadas das chamadas reais do código.
# TransactWriteItems não é uma ação IAM: a transação é autorizada pelas ações
# internas (PutItem/UpdateItem) no recurso da tabela.

# --- catalog-api: CRUD de produtos + URLs pré-assinadas do S3 -----------------
data "aws_iam_policy_document" "catalog_api" {
  statement {
    sid       = "ProductsTable"
    actions   = ["dynamodb:Scan", "dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
    resources = [aws_dynamodb_table.marketplace.arn]
  }

  statement {
    sid       = "ProductImages"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.product_images.arn}/*"]
  }

  statement {
    sid       = "OwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.lambda["catalog_api"].arn}:*"]
  }

  statement {
    sid       = "Tracing"
    actions   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "catalog_api" {
  name   = "${local.lambda_functions.catalog_api}-inline"
  role   = aws_iam_role.lambda["catalog_api"].id
  policy = data.aws_iam_policy_document.catalog_api.json
}

# --- order-api: grava pedido pending e publica OrderCreated -------------------
data "aws_iam_policy_document" "order_api" {
  statement {
    sid       = "OrdersTable"
    actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:Scan"]
    resources = [aws_dynamodb_table.marketplace.arn]
  }

  statement {
    sid       = "PublishOrderEvents"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.order_events.arn]
  }

  statement {
    sid       = "OwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.lambda["order_api"].arn}:*"]
  }

  statement {
    sid       = "Tracing"
    actions   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "order_api" {
  name   = "${local.lambda_functions.order_api}-inline"
  role   = aws_iam_role.lambda["order_api"].id
  policy = data.aws_iam_policy_document.order_api.json
}

# --- order-processor: consome a fila e confirma o pedido em transação ---------
data "aws_iam_policy_document" "order_processor" {
  statement {
    sid       = "ProcessOrderTransaction"
    actions   = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem"]
    resources = [aws_dynamodb_table.marketplace.arn]
  }

  statement {
    sid = "ConsumeOrderEvents"
    actions = [
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ChangeMessageVisibility",
    ]
    resources = [aws_sqs_queue.order_events.arn]
  }

  statement {
    sid       = "OwnLogs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.lambda["order_processor"].arn}:*"]
  }

  statement {
    sid       = "Tracing"
    actions   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "order_processor" {
  name   = "${local.lambda_functions.order_processor}-inline"
  role   = aws_iam_role.lambda["order_processor"].id
  policy = data.aws_iam_policy_document.order_processor.json
}
