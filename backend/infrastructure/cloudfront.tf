
# ==========================================
# GroceryMate - CloudFront HTTPS
# ==========================================
resource "aws_cloudfront_response_headers_policy" "grocerymate_https" {
  name = "grocerymate-https-policy"

  security_headers_config {
    content_security_policy {
      content_security_policy = "upgrade-insecure-requests"
      override                = false
    }
  }
}
# Cache deaktivieren
data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled"
}

# Viewer-Header, Cookies und Query-Strings
data "aws_cloudfront_origin_request_policy" "all_viewer" {
  name = "Managed-AllViewer"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "grocerymate" {

  enabled = true

  origin {
    domain_name = aws_lb.grocerymate.dns_name
    origin_id   = "grocerymate-alb"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"

      origin_ssl_protocols = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    target_origin_id = "grocerymate-alb"

    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = [
      "GET", "HEAD", "OPTIONS",
      "PUT", "POST", "PATCH", "DELETE"
    ]

    cached_methods = [
      "GET", "HEAD"
    ]

    compress = true

    cache_policy_id = data.aws_cloudfront_cache_policy.disabled.id

    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer.id

    response_headers_policy_id = aws_cloudfront_response_headers_policy.grocerymate_https.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name        = "grocerymate-cloudfront"
    Environment = "dev"
  }
}


# aws-cloudfront-distribution = Erstellt CloudFont 
# domain_name = Verwendet deinen vorhandenen ALB 
# redirect-to-https = Leitet auf HTTPS weiter
# cachingDisabled = Verhindert das Caching dynamischer Inhalte
# AllViewer = Leitet Header und Query-String weiter
# cloud-default-certificate = verwendete ein gültiges CloudFront -Zertificat 
