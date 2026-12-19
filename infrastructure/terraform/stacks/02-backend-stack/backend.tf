# State próprio da stack 02 no bucket criado pela 00-remote-backend-stack.
# Chave exclusiva: não reutiliza nem migra o state da 01-frontend-stack.
# O backend não aceita var.*; por isso os valores são literais.
terraform {
  backend "s3" {
    bucket              = "residencia-tfstate-196910872592"
    key                 = "residencia-foundation/02-backend-stack.tfstate"
    region              = "us-east-1"
    profile             = "residencia-terraform-backend"
    allowed_account_ids = ["196910872592"]
    encrypt             = true
    use_lockfile        = true
  }
}
