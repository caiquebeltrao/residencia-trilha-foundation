# Nova deployment sempre que o contrato publicado muda.
# O hash usa apenas valores da configuração (locals, variável e IDs), nunca o texto
# dos arquivos nem atributos lidos da API: assim fica estável entre checkouts
# (CRLF/LF) e entre refreshes. Ao adicionar um valor publicado novo na API,
# coloque-o em locals.tf e inclua-o aqui.
resource "aws_api_gateway_deployment" "this" {
  rest_api_id = aws_api_gateway_rest_api.this.id

  triggers = {
    redeployment = sha1(jsonencode({
      contract = local.api_operations
      integration_uris = {
        for name, operation in local.api_operations : name => local.api_functions[operation.function].invoke_arn
      }
      authorizer = {
        id              = aws_api_gateway_authorizer.cognito.id
        identity_source = local.authorizer_identity_source
        user_pool_arn   = aws_cognito_user_pool.this.arn
      }
      cors = {
        request_templates = local.cors_preflight_request_templates
        preflight         = local.cors_preflight_response_parameters
        gateway_responses = local.cors_gateway_response_parameters
      }
      ids = {
        resources              = values(local.api_resource_ids)
        operation_methods      = [for method in aws_api_gateway_method.operation : method.id]
        operation_integrations = [for integration in aws_api_gateway_integration.operation : integration.id]
        preflight_methods      = [for method in aws_api_gateway_method.preflight : method.id]
        preflight_integrations = [for integration in aws_api_gateway_integration.preflight : integration.id]
        preflight_responses    = [for response in aws_api_gateway_integration_response.preflight : response.id]
        gateway_responses      = [for response in aws_api_gateway_gateway_response.cors : response.id]
      }
    }))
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
