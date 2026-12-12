output "website_url" {
  description = "Open this in a browser"
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}

output "api_url" {
  description = "The public address of the API"
  value       = aws_apigatewayv2_api.orders.api_endpoint
}
