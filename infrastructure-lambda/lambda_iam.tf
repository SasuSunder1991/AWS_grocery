
# IAM-Rolle für AWS Lambda
resource "aws_iam_role" "grocerymate_lambda_role" {
  name = "grocerymate-stats-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# CloudWatch-Logs erlauben
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.grocerymate_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# SSM-Parameter lesen erlauben
resource "aws_iam_role_policy" "lambda_ssm" {
  name = "grocerymate-lambda-ssm-policy"
  role = aws_iam_role.grocerymate_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ssm:GetParameter",
        "ssm:GetParameters"
      ]
      Resource = [
        aws_ssm_parameter.db_host.arn,
        aws_ssm_parameter.db_name.arn,
        aws_ssm_parameter.db_user.arn
      ]
    }]
  })
}
# Terraform-Befehl	                Bedeutung
# aws_iam_role	                    Erstellt eine Rolle, die Lambda übernehmen darf
# sts:AssumeRole	                Erlaubt dem Lambda-Service, diese Rolle zu übernehmen
# AWSLambdaBasicExecutionRole	    Gibt Berechtigungen für CloudWatch-Logs
# ssm:GetParameters	                Erlaubt, SSM-Parameter abzurufen
# Resource	                        Beschränkt den Zugriff auf deine drei Parameter
