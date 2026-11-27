
# 1. HTTP API erstellen
resource "aws_apigatewayv2_api" "grocerymate_stats" {
  name          = "grocerymate-stats-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET"]
    allow_headers = ["content-type"]
  }
}

# 2. API Gateway mit Lambda verbinden
resource "aws_apigatewayv2_integration" "stats" {
  api_id = aws_apigatewayv2_api.grocerymate_stats.id

  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.grocerymate_stats.invoke_arn
  payload_format_version = "2.0"
}

# 3. GET /stats Route erstellen
resource "aws_apigatewayv2_route" "stats" {
  api_id    = aws_apigatewayv2_api.grocerymate_stats.id
  route_key = "GET /stats"

  target = "integrations/${aws_apigatewayv2_integration.stats.id}"
}

# 4. Stage dev erstellen
resource "aws_apigatewayv2_stage" "dev" {
  api_id      = aws_apigatewayv2_api.grocerymate_stats.id
  name        = "dev"
  auto_deploy = true
}

# 5. API Gateway darf Lambda aufrufen
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.grocerymate_stats.function_name

  principal = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.grocerymate_stats.execution_arn}/dev/GET/stats"
}

# 6. API URL ausgeben
output "stats_api_url" {
  value = "${aws_apigatewayv2_stage.dev.invoke_url}/stats"
}
