resource "aws_cloudwatch_log_group" "grocerymate" {
  name              = "/aws/grocerymate/application"
  retention_in_days = 30

  tags = {
    Name    = "GroceryMate-Application-Logs"
    Project = "GroceryMate"
  }
}

resource "aws_iam_role_policy" "grocerymate_cloudwatch_logs" {
  name = "grocerymate-cloudwatch-logs"
  role = "grocery-ec2-role"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "${aws_cloudwatch_log_group.grocerymate.arn}:*"
      }
    ]
  })
}


resource "aws_iam_role_policy" "grocerymate_cwagent" {
  name = "grocerymate-cwagent-metrics"
  role = "grocery-ec2-role"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "CWAgent"
          }
        }
      }
    ]
  })
}




# cloudwatch:PutMetricData - Der Agent darf Metriken senden 
# cloudwatch:namespace = CWAgent – Er darf sie nur im Namespace CWAgent veröffentlichen.
# role = grocery-ec2-role – Wir verwenden deine bestehende EC2-Rolle.
# Resource = "*" – Für PutMetricData ist keine Einschränkung auf einzelne Ressourcen möglich; deshalb begrenzen wir den Namespace.