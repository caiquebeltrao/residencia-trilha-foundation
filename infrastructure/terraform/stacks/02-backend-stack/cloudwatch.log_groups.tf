# Criados antes das funções para controlar a retenção (/aws/lambda/residencia-f06-*).
resource "aws_cloudwatch_log_group" "lambda" {
  for_each = local.lambda_functions

  name              = "/aws/lambda/${each.value}"
  retention_in_days = local.lambda_log_retention_in_days
}
