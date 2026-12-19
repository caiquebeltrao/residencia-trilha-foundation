# Implemente os cinco outputs do roteiro da Sprint 5:
# frontend_s3_bucket_id, frontend_cloudfront_distribution_id,
# frontend_cloudfront_distribution_domain_name, frontend_url e public_route53_zone_id.

output "frontend_bucket_name" {
  value = aws_s3_bucket.site.bucket
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.site.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.site.domain_name
}

output "site_url" {
  value = "https://${aws_route53_record.site.fqdn}"
}

output "route53_zone_id" {
  value = data.aws_route53_zone.main.zone_id
}