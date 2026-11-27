
# ==========================================
# GroceryMate - SSM Parameter Store
# ==========================================

# 1. Datenbank-Host
resource "aws_ssm_parameter" "db_host" {
  name  = "/grocerymate/prod/db_host"
  type  = "String"
  value = var.db_host

  tags = {
    Project     = "GroceryMate"
    Environment = "prod"
  }
}

# 2. Datenbankname
resource "aws_ssm_parameter" "db_name" {
  name  = "/grocerymate/prod/db_name"
  type  = "String"
  value = "grocerymate"

  tags = {
    Project     = "GroceryMate"
    Environment = "prod"
  }
}

# 3. Datenbankbenutzer
resource "aws_ssm_parameter" "db_user" {
  name  = "/grocerymate/prod/db_user"
  type  = "String"
  value = "postgres"

  tags = {
    Project     = "GroceryMate"
    Environment = "prod"
  }
}

# Datenbankpasswort sicher speichern
resource "aws_ssm_parameter" "db_password" {
  name        = "/grocerymate/prod/db_password"
  description = "GroceryMate database password"
  type        = "SecureString"

  value_wo         = var.db_password
  value_wo_version = 1

  tags = {
    Project     = "GroceryMate"
    Environment = "prod"
  }
}

# Anwendung - Umgebung
resource "aws_ssm_parameter" "app_env" {
  name  = "/grocerymate/prod/app_env"
  type  = "String"
  value = "production"
}

# Anwendung - Log-Level
resource "aws_ssm_parameter" "log_level" {
  name  = "/grocerymate/prod/log_level"
  type  = "String"
  value = "INFO"
}








# SecureString: AWS verschlüsselt den Wert mit KMS.

# value_wo: Der Wert wird nicht im Terraform-State gespeichert.

# value_wo_version = 1: Kennzeichnet die erste Version des Passwortwerts.