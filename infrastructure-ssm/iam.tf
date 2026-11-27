
# AWS-Konto und Region automatisch ermitteln
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# IAM-Richtlinie für GroceryMate

resource "aws_iam_policy" "grocerymate_ssm_read" {
  name = "grocerymate-ssm-read-policy"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = aws_secretsmanager_secret.db_credentials.arn
      },
      {
        Effect = "Allow"

        Action = [
          "ssm:GetParameter",
          "ssm:GetParametersByPath"
        ]

        Resource = "arn:aws:ssm:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:parameter/grocerymate/prod/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "grocerymate_ssm" {
  role       = "grocery-ec2-role"
  policy_arn = aws_iam_policy.grocerymate_ssm_read.arn
}


# Session Manager Zugriff für bestehende EC2-Rolle
resource "aws_iam_role_policy_attachment" "ec2_session_manager" {
  role       = "grocery-ec2-role"
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


/*    
1. IAM-Policy erstellen
- aws_iam_policy → Terraform erstellt eine IAM-Berechtigungsrichtlinie in AWS.
- grocerymate_ssm_read → Interner Name, mit dem Terraform diese Ressource anspricht.
- name → Der tatsächliche Name der Policy in AWS.
2. Policy im JSON-Format definieren
- jsonencode() → Terraform wandelt den Inhalt in JSON um, weil AWS IAM Policies im JSON-Format verwendet.
- Version = "2012-10-17" → Version der AWS-IAM-Policy-Sprache, nicht das Erstellungsdatum.
- Statement → Enthält die einzelnen Berechtigungsregeln.
3. Secrets Manager erlauben
Code	                    Bedeutung
Effect = "Allow"	        Zugriff erlauben
GetSecretValue	          Secret-Inhalt lesen
Resource	                Nur das angegebene Datenbank-Secret
4. Parameter Store erlauben
ssm:GetParameter → Einen einzelnen Parameter lesen.
ssm:GetParametersByPath → Mehrere Parameter unter einem Pfad lesen.
data.aws_region.current.name → Ermittelt deine AWS-Region.
data.aws_caller_identity.current.account_id → Ermittelt deine AWS-Kontonummer.
parameter/grocerymate/prod/* → Beschränkt den Zugriff auf Parameter unter diesem Pfad.

*/