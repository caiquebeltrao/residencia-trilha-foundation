variable "allowed_origin" {
  description = "Origem HTTPS do frontend (CloudFront da stack 01) liberada no CORS da API, do bucket de imagens e das Lambdas HTTP."
  type        = string
  default     = "https://sprint5.residencia-caique.com"

  validation {
    condition     = can(regex("^https://[a-z0-9.-]+$", var.allowed_origin))
    error_message = "Use apenas esquema https e host, sem caminho nem barra final."
  }
}
