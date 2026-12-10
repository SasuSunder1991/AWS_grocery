# Grocerymate -AutoScaling Group
resource "aws_autoscaling_group" "grocerymate" {
  name = "grocerymate-asg"

  min_size         = 2
  max_size         = 2
  desired_capacity = 2

  # Private Subnetze in zwei AZs
  vpc_zone_identifier = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id,

  ]
  # Launch Template
  launch_template {
    id      = aws_launch_template.grocerymate.id
    version = "$Latest"
  }
  # Verbindung mit der Traget Group
  target_group_arns = [
    aws_lb_target_group.grocerymate.arn
  ]
}