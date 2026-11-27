
# GroceryMate Lambda-Funktion erstellen

resource "aws_lambda_function" "grocerymate_stats" {

  # Name der Funktion in AWS
  function_name = "grocerymate-stats"

  # IAM-Rolle aus lambda_iam.tf
  role = aws_iam_role.grocerymate_lambda_role.arn

  # Pfad zur ZIP-Datei
  filename = "${path.module}/../lambda/stats_processor.zip"

  # Erkennt Änderungen an der ZIP-Datei
  source_code_hash = filebase64sha256(
    "${path.module}/../lambda/stats_processor.zip"
  )

  # Python-Version
  runtime = "python3.11"

  # Einstiegspunkt der Python-Funktion
  handler = "lambda_function.lambda_handler"

  # Maximale Ausführungszeit
  timeout = 10

  # Arbeitsspeicher in MB
  memory_size = 128

  # Testwerte
  environment {
    variables = {
      TOTAL_USERS = "10"
      TOTAL_ITEMS = "25"
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_ssm
  ]
}
