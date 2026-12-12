terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

variable "project" {
  description = "Prefix used in the names of everything this project creates"
  type        = string
  default     = "garment-serverless"
}

# Used to make the S3 bucket name unique across all of AWS
data "aws_caller_identity" "me" {}
