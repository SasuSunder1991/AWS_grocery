resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}
resource "aws_iam_role" "github_deploy" {
  name        = "GroceryMate-GitHub-Deploy-Role"
  description = "Allows GitHub Actions to push GroceryMate Docker images to Amazon ECR using OIDC."

  tags = {
    Project = "GroceryMate"
    Purpose = "CI-CD"
  }

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = "repo:SasuSunder1991@171799091/AWS_grocery@1392351005:ref:refs/heads/main"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "github_deploy_ecr" {
  name = "GroceryMate-GitHub-Deploy-RolePolicy"
  role = aws_iam_role.github_deploy.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ECRLogin"
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Sid    = "ECRPushImage"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:BatchGetImage"

        ]
        Resource = "arn:aws:ecr:eu-central-1:614099836812:repository/grocerymate-backend"
      }
    ]
  })
}
resource "aws_iam_role_policy" "github_terraform_plan" {
  name = "GroceryMate-Terraform-Plan-Policy"
  role = aws_iam_role.github_deploy.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "TerraformPlanReadOnly"
        Effect = "Allow"
        Action = [
          "ec2:DescribeImages",
          "ec2:DescribeManagedPrefixLists",
          "ec2:GetManagedPrefixListEntries",
          "cloudfront:ListCachePolicies",
          "cloudfront:GetCachePolicy",
          "cloudfront:ListOriginRequestPolicies",
          "cloudfront:GetOriginRequestPolicy"
        ]
        Resource = "*"
      },
       {
        Sid      = "TerraformStateList"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::grocerymate-terraform-state-614099836812"
      },
      {
        Sid      = "TerraformStateRead"
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::grocerymate-terraform-state-614099836812/grocerymate/terraform.tfstate"
      },
      {
        Sid    = "TerraformStateLock"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::grocerymate-terraform-state-614099836812/grocerymate/terraform.tfstate.tflock"
      }
    ]
  })

}
