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

variable "db_password" {
    description = "DB password"
    type = string
    default = "password"
}