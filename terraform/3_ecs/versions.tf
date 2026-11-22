# file: versions.tf

terraform {
    required_version = ">= 1.9"

    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = ">= 6.61"
        }
    }
}

provider "aws" {
    region = var.region

    # Automatically tag AWS resources
    # to calculate cost
    default_tags {
        tags = {
            Project = "terraform-ecs-fargate-book"
        }
    }
}