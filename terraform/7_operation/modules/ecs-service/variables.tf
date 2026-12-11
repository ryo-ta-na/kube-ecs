# file: modules/ecs-service/variables.tf

# Common variables with no defualt values
variable "region" {
    description = "The region in which you create AWS resources"
    type = string
}

variable "project" {
    description = "Prefix for resource names"
    type = string
}

variable "name" {
    description = "Name of Services"
    type = string
}

variable "image" {
    description = "Container image"
    type = string
}


# AWS resources outside of this Terraform module
variabvle "cluster_id" {
    description = "ECS cluster ID"
    type = string
}

variable "subnet_ids" {
    description = "Subnets for ECS Tasks"
    type = list(string)
}

variable "security_group_ids" {
    description = "SGs for ECS Tasks"
    type = list(string)
}

variable "execution_role_arn" {
    description = "Task Execution role ARN"
    type = string
}

variable "log_group_name" {
    description = "Log group name"
    type = string
}


# Variables with default values
variable "cpu" {
    description = "CPU value for ECS task definitions"
    type = number
    default = 512
}

variable "memory" {
    description = "Memory value for ECS task definitions"
    type = number
    default = 1024
}

variable "cpu_architecture" {
    description = "X86_64 or ARM64"
    type = string
    default = "X86_64"

    validation {
        condition = contains(["X86_64", "ARM64"], VAR.cpu_architecture)
        error_message = "cpu_architecture has to be either X86_64 or ARM64"
    }
}

variable "container_port" {
    description = "Listening port number on containers"
    type = number
    default = 8080
}

variable "assign_public_ip" {
    description = "Whether public ip addresses are neneded: true if not NGWs"
    type = bool
    default = true
}

variable "desired_count" {
    description = "The desired number of ECS tasks"
    type = number
    default = 1
}

variable "capacity_provider_strategy" {
    description = <<-EOT
        If not defined, launch_type = FARGATE
        If no weight, no ECS tasks are created
    EOT
    type = list(object({
        capacity_provider = string
        weight = number
        base = optional(number)
    }))
    default = []
}