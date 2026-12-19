# file: tds.tf

# RDS DB Subnet Group
resource "aws_db_subnet_group" "main" {
    name       = "${var.project}-db-subnet-group"
    subnet_ids = values(aws_subnet.private_db)[*].id

    tags = {
        Name = "${var.project}-db-subnet-group"
    }
}

# RDS Security Group
resource "aws_security_group" "rds" {
    name        = "${var.project}-rds"
    description = "Allow PostgreSQL traffic from ECS tasks"
    vpc_id      = aws_vpc.main.id

    tags = {
        Name = "${var.project}-rds"
    }
}

# Allow PostgreSQL from ECS tasks only
resource "aws_vpc_security_group_ingress_rule" "rds_from_ecs" {
    security_group_id            = aws_security_group.rds.id
    referenced_security_group_id = aws_security_group.task.id

    from_port   = 5432
    to_port     = 5432
    ip_protocol = "tcp"
}

# RDS PostgreSQL Instance
resource "aws_db_instance" "main" {
    identifier = "${var.project}-db"

    engine         = "postgres"
    engine_version = "18.7"
    instance_class = "db.t4g.micro"

    allocated_storage = 20
    storage_type      = "gp3"
    storage_encrypted = true

    db_name  = "appdb"
    username = "appuser"

    manage_master_user_password = true

    port = 5432

    db_subnet_group_name   = aws_db_subnet_group.main.name
    vpc_security_group_ids = [aws_security_group.rds.id]

    publicly_accessible = false

    multi_az = false

    backup_retention_period = 7

    deletion_protection = false
    skip_final_snapshot = false
    final_snapshot_identifier = "${var.project}-final-snapshot"

    tags = {
        Name = "${var.project}-db"
    }
}