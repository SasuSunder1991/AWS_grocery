# GroceryMate - Auto Scaling Group
resource "aws_autoscaling_group" "grocerymate" {
  name = "grocerymate-asg"

  min_size         = 2
  max_size         = 2
  desired_capacity = 2

  health_check_type         = "ELB"
  health_check_grace_period = 300

  # Private Subnetze in zwei AZs
  vpc_zone_identifier = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id,
  ]

  # Launch Template
  launch_template {
    id      = aws_launch_template.grocerymate.id
    version = aws_launch_template.grocerymate.latest_version
  }

  # Verbindung mit der Target Group
  target_group_arns = [
    aws_lb_target_group.grocerymate.arn
  ]

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 300
    }
  }

  depends_on = [
    aws_route_table_association.private_1,
    aws_route_table_association.private_2,
    aws_iam_role_policy_attachment.grocerymate_ecr_read
  ]
}
