variable "db_password" {
  description = "Database password for GroceryMate"
  type        = string
  sensitive   = true
  ephemeral   = true
}
variable "db_host" {
  description = "RDS database endpoint for GroceryMate"
  type        = string
}

# ephemeral = true sorgt dafür, dass Terraform den Variablenwert nicht in Plan- oder State-Dateien speichert. 
# In Kombination mit value_wo ist das für unsere Aufgabe geeignet