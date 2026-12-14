resource "aws_iam_instance_profile" "grocerymate" {
  name = "grocerymate-ec2-profile"
  role = "grocery-ec2-role"
}

resource "aws_iam_role_policy_attachment" "grocerymate_ecr_read" {
  role       = "grocery-ec2-role"
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}