
# ==========================================
# GroceryMate - ALB Lab Security Group
# Für die vorhandene Ubuntu-EC2-VPC
# ==========================================

resource "aws_security_group" "alb_lab" {
  name        = "grocerymate-alb-lab-sg"
  description = "Temporary ALB Security Group for GroceryMate Lab"

  vpc_id = "vpc-0f7c54d970cfb9a7c"

  ingress {
    description = "HTTP for ALB Lab"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "grocerymate-alb-lab-sg"
  }
}
