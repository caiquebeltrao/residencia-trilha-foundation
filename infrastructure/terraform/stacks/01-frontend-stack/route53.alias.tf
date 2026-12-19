# Implemente aws_route53_record.frontend conforme o roteiro.
# O A Alias do domínio customizado aponta para a distribuição CloudFront.
# A zona DNS fica na mesma conta do laboratório, sem outro provider.


resource "aws_route53_record" "site" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "sprint5.residencia-caique.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}