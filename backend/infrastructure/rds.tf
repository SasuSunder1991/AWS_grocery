# ==========================================
# GroceryMate - RDS PostgreSQL
# ==========================================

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

  db_subnet_group_name   = aws_db_subnet_group.grocerymate.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  multi_az           = false
  apply_immediately = true

  backup_retention_period = 1
  backup_window           = "21:16-21:46"
  copy_tags_to_snapshot   = true

  publicly_accessible = false

  lifecycle {
    prevent_destroy = true
  }
}
