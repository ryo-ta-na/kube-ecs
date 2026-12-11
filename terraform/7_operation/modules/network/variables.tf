# file: modules/network/variables.tf

variable "project" {
    description = "Prefix for resource names"
    type = string
    default = "ecs-book"
}

variable "vpc_cidr" {
    description = "VPC CIDR"
    type = string
    default = "10.0.0.0/16"
}

variable "az_count" {
    description = "The number of AZs: ALB requires more than one"
    type = number
    default = 2
}
