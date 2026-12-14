
# ==========================================
# GroceryMate - Security Groups
# CloudFront Variante B
# ==========================================

# 1. AWS CloudFront Prefix List suchen
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# ==========================================
# 2. Security Group für ALB
# ==========================================

resource "aws_security_group" "alb" {
  name        = "grocerymate-alb-sg"
  description = "Security Group for Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  # HTTP Port 80 nur von CloudFront
  ingress {
    description = "HTTP from CloudFront only"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    prefix_list_ids = [
      data.aws_ec2_managed_prefix_list.cloudfront.id
    ]
  }

  # Ausgehender Verkehr
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "grocerymate-alb-sg"
  }
}

# ==========================================
# 3. Security Group für EC2 (Flask)
# ==========================================

resource "aws_security_group" "ec2" {
  name        = "grocerymate-ec2-sg"
  description = "Allow Flask traffic from ALB"
  vpc_id      = aws_vpc.main.id

  # Flask Port 5000 nur vom ALB
  ingress {
    description = "Flask from ALB"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"

    security_groups = [
      aws_security_group.alb.id
    ]
  }

  # Ausgehender Verkehr
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "grocerymate-ec2-sg"
  }
}
# ==========================================
# Security Group für RDS PostgreSQL
# ==========================================

resource "aws_security_group" "rds" {
  name        = "grocerymate-ha-rds-sg"
  description = "Allow PostgreSQL traffic from application"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "PostgreSQL from EC2"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"

    security_groups = [
      aws_security_group.ec2.id
    ]
  }

  tags = {
    Name = "grocerymate-ha-rds-sg"
  }
}
