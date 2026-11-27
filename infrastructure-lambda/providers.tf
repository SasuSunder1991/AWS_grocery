terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
  profile = "SapnaSunder"
}

# Was bedeutet das?
# - required_providers: Terraform benötigt den AWS-Provider.
# - hashicorp/aws: Der offizielle AWS-Provider.
# - region = "eu-central-1": AWS-Region Frankfurt.