terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = "~> 1.17.3"
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Project     = "terraform-aws-vpc-nginx"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}

