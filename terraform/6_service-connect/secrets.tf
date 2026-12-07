# file: secrets.tf

# AWS Secrets Manager
# DB credentials
resource "aws_secretsmanager_secret" "db" {
    name = "${var.project}/db"

    # Disabe preventing the same credentail from being used again
    # Default: 30 days
    recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
    secret_id = aws_secretsmanager_secret.db.id

    # secret_string_wo : supported in Terraform 1.11 and later
    secret_string = jsonencode({
        username = "app"
        password = var.db_password
    })
}

# SSM Parameter Store
# API endpoint
resource "aws_ssm_parameter" "api_endpoint" {
    name = "/${var.project}/api-endpoint"
    type = "String"
    value = "http://api:8080"
}