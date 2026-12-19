resource "aws_api_gateway_rest_api" "this" {
  name        = "${local.name_prefix}-rest-api"
  description = "API REST do marketplace (Sprint 2 recriada em Terraform)."

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

# A SPA envia o ID token no header Authorization; os claims chegam às Lambdas
# em requestContext.authorizer.claims (integração proxy REST v1).
resource "aws_api_gateway_authorizer" "cognito" {
  name            = "${local.name_prefix}-cognito"
  rest_api_id     = aws_api_gateway_rest_api.this.id
  type            = "COGNITO_USER_POOLS"
  identity_source = "method.request.header.Authorization"
  provider_arns   = [aws_cognito_user_pool.this.arn]
}
