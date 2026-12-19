# Antes do terraform init, adicione o trecho backend.tf completo do App.
# Preencha bucket, key, region, profile e allowed_account_ids do laboratório.
# O bucket e a região vêm dos outputs da 00-remote-backend-stack já aplicada.
# Não use var.* nem copie o state local da stack anterior.
# Inclua use_lockfile = true para bloquear operações concorrentes no state.

terraform {
  backend "s3" {
    bucket              = "residencia-tfstate-196910872592"
    key                 = "sprint-05/frontend/terraform.tfstate"
    region              = "us-east-1"
    profile             = "residencia"
    allowed_account_ids = ["196910872592"]
    encrypt             = true
    use_lockfile        = true
  }
}
