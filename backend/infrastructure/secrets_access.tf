# ==========================================
# GroceryMate - Secrets Manager Zugriff
# ==========================================

# Vorhandenes Secret anhand des Namens finden
data "aws_secretsmanager_secret" "grocerymate_db" {
  name = "grocerymate/prod/db-credentials"
}

# IAM Policy nach dem Least-Privilege-Prinzip
resource "aws_iam_policy" "grocerymate_db_secret_read" {
  name        = "grocerymate-db-secret-read"
  description = "Allows EC2 to read the GroceryMate database secret"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = data.aws_secretsmanager_secret.grocerymate_db.arn
      }
    ]
  })
}

# Policy an bestehende EC2-Rolle anhängen
resource "aws_iam_role_policy_attachment" "grocerymate_db_secret_read" {
  role       = "grocery-ec2-role"
  policy_arn = aws_iam_policy.grocerymate_db_secret_read.arn
}