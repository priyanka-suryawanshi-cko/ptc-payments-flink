provider "spacelift" {
  api_key_endpoint = "https://${local.spacelift_org}.app.spacelift.io"
  api_key_id       = jsondecode(data.aws_secretsmanager_secret_version.spacelift.secret_string)["${local.spacelift_org}-id"]
  api_key_secret   = jsondecode(data.aws_secretsmanager_secret_version.spacelift.secret_string)["${local.spacelift_org}-secret"]
}

provider "aws" {
  region = "eu-west-1"
}

terraform {
  backend "s3" {}
  required_providers {
    spacelift = {
      source = "spacelift.io/spacelift-io/spacelift"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 3.0"
    }
  }
}
