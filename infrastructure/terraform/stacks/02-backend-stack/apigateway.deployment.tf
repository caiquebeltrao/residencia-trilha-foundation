# Nova deployment sempre que o contrato muda: hash dos arquivos da API, do contrato,
# da origem CORS e dos IDs de todos os elementos publicados.
resource "aws_api_gateway_deployment" "this" {
  rest_api_id = aws_api_gateway_rest_api.this.id

  triggers = {
    redeployment = sha1(jsonencode([
      [for file in sort(fileset(path.module, "apigateway.*.tf")) : filesha1("${path.module}/${file}")],
      local.api_operations,
      var.allowed_origin,
      aws_api_gateway_authorizer.cognito.id,
      values(local.api_resource_ids),
      [for method in aws_api_gateway_method.operation : method.id],
      [for integration in aws_api_gateway_integration.operation : integration.id],
      [for method in aws_api_gateway_method.preflight : method.id],
      [for integration in aws_api_gateway_integration.preflight : integration.id],
      [for response in aws_api_gateway_integration_response.preflight : response.id],
      [for response in aws_api_gateway_gateway_response.cors : response.id],
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "prod" {
  rest_api_id          = aws_api_gateway_rest_api.this.id
  deployment_id        = aws_api_gateway_deployment.this.id
  stage_name           = "prod"
  xray_tracing_enabled = true
}
