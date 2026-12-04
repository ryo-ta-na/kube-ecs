# file: variables.tf

variable "region" {
    description = "The region in which you create AWS resources"
    type = string
    default = "ap-northeast-1"
}

variable "project" {
    description = "Prefix for resource names"
    type = string
    default = "ecs-book"
}

variable "container_port" {
    description = "Listening port number on containers"
    type = number
    default = 8080
}

variable "test_listener_port" {
    description = "Listening port number on ALB listeners"
    type = number
    default = 9080
}

variable "desired_count" {
    description = "The desired number of containers"
    type = number
    default = 2
}

variable "deployment_strategy" {
    description = "Deployment strategy: ROLLING, BLUE_GREEN, LINEAR, or CANARY"
    type = string
    default = "BLUE_GREEN"

    validation {
        condition = contains(
            ["ROLLING", "BLUE_GREEN", "LINEAR", "CANARY"],
            var.deployment_strategy
        )

        error_message = "Deployment strategy must be either ROLLING, BLUE_GREEN, LINEAR, or CANARY"
    }
}

# BLUE_GREEN deployment strategy
variable "bake_time_in_minutes" {
    description = "How long blue containers remain before deletion"
    type = number
    default = 5
}

# CANARY deployment strategy
variable "canary_percent" {
    description = "The percentage of green containers"
    type = number
    default = 10
}

variable "canary_bake_time_in_minutes" {
    description = "How long blue containers remain before deletion"
    type = number
    default = 1
}

# LINEAR deployment strategy
variable "step_percent" {
    description = "The percentage of green containers"
    type = number
    default = 25
}

variable "step_bake_time_in_minutes" {
    description = "How long blue containers remain undeleted"
    type = number
    default = 1
}