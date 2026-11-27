resource "aws_ssm_parameter" "db_host" {
  name  = "/grocerymate/db_host"
  type  = "String"
  value = "localhost"
}
resource "aws_ssm_parameter" "db_name" {
  name  = "/grocerymate/db_name"
  type  = "String"
  value = "grocerymate"
}
resource "aws_ssm_parameter" "db_user" {
  name  = "/grocerymate/db_user"
  type  = "String"
  value = "grocerymate_app"
}

# /grocerymate/db_host	Adresse der Datenbank
# /grocerymate/db_name	Name der Datenbank
# /grocerymate/db_user	Benutzername der Datenbank
# resource bedeutet: Terraform soll eine AWS-Ressource verwalten.

# aws_ssm_parameter ist der Ressourcentyp.

# db_name ist der interne Name in Terraform.

# name ist der Parametername in AWS.

# type = "String" bedeutet, dass der Wert als Text gespeichert wird.

# value ist der gespeicherte Wert.