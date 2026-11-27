# GroceryMate - AWS Secrets Manager

resource "aws_secretsmanager_secret" "db_credentials" {
  name        = "grocerymate/prod/db-credentials"
  description = "Database credentials for GroceryMate"

  tags = {
    Project     = "GroceryMate"
    Environment = "prod"
  }
}



resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id

  secret_string_wo = jsonencode({
    username = "postgres"
    password = var.db_password
    engine   = "postgres"
    host     = var.db_host
    port     = 5432
    dbname   = "grocerymate"
  })

  secret_string_wo_version = 1
}









/*
aws_secretmanger_secret definiert ein neues AWS -Secret
name legt den Name fest , unter dem deine App das Secret später abruft 
AWS Secrets Manager verschlüsselt den Secret-Wert standardmäßig mit einem AWS-verwalteten KMS-Schlüssel.

Dieser Code erstellt zunächst nur den Secret-Eintrag. Die sechs JSON-Felder (username, password, engine, host, port, dbname) müssen wir anschließend noch sicher hinterlegen.

secret_id= Verknüft die Zugangsdaten mit deinem Secret
jsoncode() = wandelt die sechs Werte in einen JSON-String um 
password = var.db_Password = Verwendet deine geschützte Passwortvariable 
secret_string_wo = übergibt den wert, ohne ihn in Terraform State zu speichern 
secret _string _wo_version = 1 kenneichnet die erste version für Terraform 
  host     = "grocerymate-rds.c360uqc2mtpe.eu-central-1.rds.amazonaws.com"
*/