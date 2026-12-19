# Tabela única da Sprint 2: produtos (pk=PRODUCT#<id>) e pedidos (pk=ORDER#<id>).
resource "aws_dynamodb_table" "marketplace" {
  name         = "${local.name_prefix}-marketplace"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "pk"

  attribute {
    name = "pk"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }
}
