# file: bootstrap/main.tf

# fix version
terraform {
    required_version = ">= 1.10"

    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 6.61"
        }
    }
}

# Provider
provider "aws" {
    region = var.region

    default_tags {
        tags = {
            Project = "terraform-ecs-fargate-book"
        }
    }
}

# Variable: region
variable "region" {
    description = "The region in which you create AWS resources"
    type = string
    default = "ap-northeast-1"
}

# Variable: bucket_name
variable "bucket_name" {
    description = "The name of an S3 bucket where tf states are stored"
    type = string
}

# S3 bucket where tf states are stored
resource "aws_s3_bucket" "tfstate" {
    bucket = var.bucket_name
}

# Enable versioning
resource "aws_s3_bucket_versioning" "tfstate" {
    bucket = aws_s3_bucket.tfstate.id

    versioning_configuration {
        status = "Enabled"
    }
}

# Enable SSE
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
    bucket = aws_s3_bucket.tfstate.id

    rule {
        apply_server_side_encryption_by_default {
            sse_algorithm = "AES256"
        }
    }
}

# Public access configuration
resource "aws_s3_bucket_public_access_block" "tfstate" {
    bucket = aws_s3_bucket.tfstate.id

    block_public_acls = true
    block_public_policy = true
    ignore_public_acls = true
    restrict_public_buckets = true
}

# Output: bucket_name
output "bucket_name" {
  description = "backend.tf の bucket に書く値"
  value       = aws_s3_bucket.tfstate.id
}