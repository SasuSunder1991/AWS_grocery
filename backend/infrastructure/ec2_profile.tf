resource "aws_iam_instance_profile" "grocerymate" {
  name = "grocerymate-ec2-profile"
  role = "grocery-ec2-role"
}
