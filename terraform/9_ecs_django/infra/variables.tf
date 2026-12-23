# file: variables.tf


# Project name
variable "project" {
    description = "Prefix for resource names"
    type = string
    default = "graphapp2-ecs-tf"
}


# Region
variable "region" {
    description = "The region in which you create AWS resources"
    type = string
    default = "ap-northeast-1"
}


# AZs
variable "azs" {
    description = "List of availability zones"
    type        = list(string)
    default     = ["ap-northeast-1a", "ap-northeast-1c"]

    validation {
        condition     = length(var.azs) == 2
        error_message = "Exactly two Availability Zones must be specified."
    }
}


# CIDR block for VPC
variable "cidr_block" {
    description = "VPC CIDR block"
    type        = string
    default     = "192.168.0.0/16"
}


# subnets
variable "public_subnets" {
    description = "List of public subnets"
    type        = list(string)
    default     = ["192.168.1.0/24", "192.168.2.0/24"] # Public subnet

    validation {
        condition     = length(var.public_subnets) == length(var.azs)
        error_message = "The number of subnet CIDRs must match the number of AZs."
    }
}

variable "private_ecs_task_subnets" {
    description = "List of private subnets for ECS Tasks"
    type        = list(string)
    default     = ["192.168.51.0/24", "192.168.52.0/24"] # ECS Task subnet

    validation {
        condition     = length(var.private_ecs_task_subnets) == length(var.azs)
        error_message = "The number of subnet CIDRs must match the number of AZs."
    }
}

variable "database_subnets" {
    description = "List of database subnets"
    type        = list(string)
    default     = [ "192.168.101.0/24", "192.168.102.0/24"] # DB subnet

    validation {
        condition     = length(var.database_subnets) == length(var.azs)
        error_message = "The number of subnet CIDRs must match the number of AZs."
    }
}


# DB engine
# Specify in terraform.tfvars
variable "db_engine" {
    description = "DB engine for RDS"
    type = string
}

variable "db_engine_version" {
    description = "DB engine version"
    type = string
}


# ECS container port
variable "container_port" {
    description = "Listening port number on containers"
    type = number
    default = 8000
}