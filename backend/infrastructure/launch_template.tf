# ==========================================
# GroceryMate - Launch Template
# ==========================================

resource "aws_launch_template" "grocerymate" {
  name_prefix   = "grocerymate-lt-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    app_image_tag   = var.app_image_tag
    public_base_url = "https://${aws_cloudfront_distribution.grocerymate.domain_name}"
  }))

  # IAM Instance Profile
  iam_instance_profile {
    name = aws_iam_instance_profile.grocerymate.name
  }

  # Security Group
  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  # EBS-Verschlüsselung
  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "grocerymate-asg-ec2"
    }
  }
}