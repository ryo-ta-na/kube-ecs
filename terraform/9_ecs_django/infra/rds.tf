# file: tds.tf

# RDS DB Subnet Group
resource "aws_db_subnet_group" "main" {
    name       = "${var.project}-db-subnet"
    subnet_ids = values(aws_subnet.private_db)[*].id

    tags = {
        Name = "${var.project}-db-subnet"
    }
}

# RDS Security Group
resource "aws_security_group" "rds" {
    name        = "${var.project}-db-sg"
    description = "Allow PostgreSQL traffic from ECS tasks"
    vpc_id      = aws_vpc.main.id

    tags = {
        Name = "${var.project}-db-sg"
    }
}

# Allow PostgreSQL from ECS tasks only
resource "aws_vpc_security_group_ingress_rule" "rds_from_ecs" {
    security_group_id            = aws_security_group.rds.id
    referenced_security_group_id = aws_security_group.task.id

    from_port   = var.db_port
    to_port     = var.db_port
    ip_protocol = "tcp"
}

# RDS Instance
resource "aws_db_instance" "main" {
    identifier = "${var.project}-db"

    engine         = var.db_engine
    engine_version = var.db_engine_version
    instance_class = "db.t4g.micro"

    allocated_storage = 20
    storage_type      = "gp3"
    storage_encrypted = true

    db_name  = var.db_name
    username = var.db_user

    # manage_master_user_password = true
    password_wo = var.db_password
    password_wo_version = 1

    port = var.db_port

    db_subnet_group_name   = aws_db_subnet_group.main.name
    vpc_security_group_ids = [aws_security_group.rds.id]

    publicly_accessible = false

    multi_az = false

    backup_retention_period = 7

    deletion_protection = false
    skip_final_snapshot = true
    final_snapshot_identifier = "${var.project}-final-snapshot"

    tags = {
        Name = "${var.project}-db"
    }
}