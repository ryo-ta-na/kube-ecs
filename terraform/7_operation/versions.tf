# file: versions.tf

terraform {
    required_version = ">= 1.10"

    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 6.61"
        }
    }
}

provider "aws" {
    region = var.region

    default_tags {
        tags = {
            Project = "terraform-ecs-fargate-book"
        }
    }
}