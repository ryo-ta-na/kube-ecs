# file: secrets.tf

# AWS Secrets Manager
# Django Secret Key
resource "aws_secretsmanager_secret" "django_secret_key" {
  name                    = "${var.project}-django-secret-key"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "django" {
  secret_id = aws_secretsmanager_secret.django_secret_key.id

  secret_string_wo = jsonencode({
    secret_key = var.django_secret_key
  })

  secret_string_wo_version = 1
}


# DB credentials
resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project}-db-secret"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id

  secret_string_wo = jsonencode({
    username = var.db_user
    password = var.db_password
  })

  secret_string_wo_version = 1
}


# SSM Parameter Store
# Django DEBUG
resource "aws_ssm_parameter" "django_debug" {
  name  = "${var.project}-django-debug"
  type  = "String"
  value = var.django_debug
}


# DB Name
resource "aws_ssm_parameter" "db_name" {
  name  = "${var.project}-db-name"
  type  = "String"
  value = var.db_name
}


# DB Host
resource "aws_ssm_parameter" "db_host" {
  name  = "${var.project}-db-host"
  type  = "String"
  value = aws_db_instance.main.address
}


# DB Port
resource "aws_ssm_parameter" "db_port" {
  name  = "${var.project}-db-port"
  type  = "String"
  value = var.db_port
}


# ALB DNS name
resource "aws_ssm_parameter" "alb_dns_name" {
  name  = "${var.project}-alb-dns-name"
  type  = "String"
  value = aws_lb.main.dns_name
}