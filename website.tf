# The drawer that holds the web page
resource "aws_s3_bucket" "site" {
  bucket        = "${var.project}-site-${data.aws_caller_identity.me.account_id}"
  force_destroy = true # lets "terraform destroy" empty the drawer first
}

# This drawer holds only a public web page, so the safety lock is off for this bucket only
resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site.id
  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  index_document {
    suffix = "index.html"
  }
}

# Everyone may read files; nobody may change them
resource "aws_s3_bucket_policy" "site" {
  bucket     = aws_s3_bucket.site.id
  depends_on = [aws_s3_bucket_public_access_block.site]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicRead"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.site.arn}/*"
    }]
  })
}

# The page itself. The API address is filled in automatically.
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.site.id
  key          = "index.html"
  content_type = "text/html"
  content      = templatefile("${path.module}/web/index.html.tpl", { api_url = aws_apigatewayv2_api.orders.api_endpoint })
  etag         = md5(templatefile("${path.module}/web/index.html.tpl", { api_url = aws_apigatewayv2_api.orders.api_endpoint }))
}
