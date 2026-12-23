# file: variables_secrets_params.tf
# Specify values in terraform.tfvars


# Secrets
# Django
variable "django_secret_key" {
    description = "The secret key used by Django"
    type        = string
    sensitive   = true
    ephemeral   = true
}


# DB credentials
variable "db_user" {
    description = "DB user"
    type        = string
}


variable "db_password" {
    description = "DB password"
    type        = string
    sensitive   = true
    ephemeral   = true
}


# Parameters
# Django DEBUG
variable "django_debug" {
    description = "1 to enable DEBUG"
    type        = string
    default     = "0"
}


# DB Name
variable "db_name" {
    description = "DB name (no hyphens)"
    type        = string
}


# Needed when using Docker Desktop
# Not needed when using ECS
# # DB Host
# variable "aws_ssm_parameter" "db_host" {
#   name  = "${var.project}-db-host"
#   type  = "String"
# }


# DB Port
variable "db_port" {
    description = "DB port"
    type        = number
    default     = 5432
}