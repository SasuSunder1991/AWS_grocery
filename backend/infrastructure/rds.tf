# ==========================================
# GroceryMate - RDS PostgreSQL
# ==========================================

# 1. DB Subnet Group
resource "aws_db_subnet_group" "grocerymate" {
  name = "grocerymate-ha-db-subnet-group"

  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  tags = {
    Name = "grocerymate-ha-db-subnet-group"
  }
}

# 2. RDS-Datenbank
resource "aws_db_instance" "grocerymate" {
  identifier     = "grocerymate-rds"
  engine         = "postgres"
  engine_version = "18.3"
  instance_class = "db.t4g.micro"

  allocated_storage     = 20
  max_allocated_storage = 1000
  storage_type          = "gp2"
  storage_encrypted     = true

  db_name  = "grocerymate"
  username = "postgres"

  # Verbindung mit der DB Subnet Group
db_subnet_group_name = aws_db_subnet_group.grocerymate.name

# Verbindung mit der RDS Security Group
vpc_security_group_ids = [aws_security_group.rds.id]

# Single-AZ aus Kostengründen
  multi_az = false

  # Automatisierte Backups
  backup_retention_period = 1
  backup_window           = "21:16-21:46"
  copy_tags_to_snapshot   = true

  # Kein öffentlicher Datenbankzugriff
  publicly_accessible = false

  # Schutz vor versehentlichem Löschen
  lifecycle {
    prevent_destroy = true
  }
}
