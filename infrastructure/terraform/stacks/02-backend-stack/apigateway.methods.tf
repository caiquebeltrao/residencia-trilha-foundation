# As sete operações de negócio de local.api_operations:
# authorizer Cognito + integração Lambda proxy + permissão de invocação restrita à rota.

resource "aws_api_gateway_method" "operation" {
  for_each = local.api_operations

  rest_api_id   = aws_api_gateway_rest_api.this.id
  resource_id   = local.api_resource_ids[each.value.resource]
  http_method   = each.value.http_method
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito.id

  request_parameters = each.value.resource == "product" ? { "method.request.path.id" = true } : null
}

resource "aws_api_gateway_integration" "operation" {
  for_each = local.api_operations

  rest_api_id             = aws_api_gateway_rest_api.this.id
  resource_id             = aws_api_gateway_method.operation[each.key].resource_id
  http_method             = aws_api_gateway_method.operation[each.key].http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = local.api_functions[each.value.function].invoke_arn
}

resource "aws_lambda_permission" "api_operation" {
  for_each = local.api_operations

  statement_id  = "AllowApiGateway-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = local.api_functions[each.value.function].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.this.execution_arn}/*/${each.value.http_method}${each.value.arn_path}"
}
