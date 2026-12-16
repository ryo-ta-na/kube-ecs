# file: ecs.tf

# ECS Cluster
resource "aws_ecs_cluster" "main" {
    name = var.project
}

# Log Storage Period
resource "aws_cloudwatch_log_group" "app" {
    name = "/ecs/${var.project}"
    retention_in_days = 7
}

# Task Definition
resource "aws_ecs_task_definition" "app" {
    family = "${var.project}-app"
    network_mode = "awsvpc"
    requires_compatibilities = ["FARGATE"]
    cpu = "256"
    memory = "512"
    execution_role_arn = aws_iam_role.task_execution.arn

    container_definitions = jsonencode([
        {
            name = "app"
            image = "${aws_ecr_repository.app.repository_url}:v1"
            essential = true

            portMappings = [
                {
                    containerPort = var.container_port
                    protocol = "tcp"
                }
            ]

            logConfiguration = {
                logDriver = "awslogs"
                options = {
                    "awslogs-group" = aws_cloudwatch_log_group.app.name
                    "awslogs-region" = var.region
                    "awslogs-stream-prefix" = "app"
                }
            }
        }
    ])
}

# Task SG
resource "aws_security_group" "task" {
    name = "${var.project}-task"
    description = "Allow traffic from ALB only"
    vpc_id = aws_vpc.main.id

    tags = {
        Name = "${var.project}-task"
    }
}

# Ingress rule for Task SG
resource "aws_vpc_security_group_ingress_rule" "task_from_alb" {
    security_group_id = aws_security_group.task.id
    referenced_security_group_id = aws_security_group.alb.id
    from_port = var.container_port
    to_port = var.container_port
    ip_protocol = "tcp"
}

# Egress rule for Task SG
resource "aws_vpc_security_group_egress_rule" "task_all" {
    security_group_id = aws_security_group.task.id
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "-1"
}

# Service in ECS Cluster
resource "aws_ecs_service" "app" {
    name = "${var.project}-app"
    cluster = aws_ecs_cluster.main.id
    task_definition = aws_ecs_task_definition.app.arn
    desired_count = 2
    launch_type = "FARGATE"

    health_check_grace_period_seconds = 60

    network_configuration {
        subnets = values(aws_subnet.private_ecs_task)[*].id
        security_groups = [aws_security_group.task.id]
        assign_public_ip = false
    }

    load_balancer {
        target_group_arn = aws_lb_target_group.app.arn
        container_name = "app"
        container_port = var.container_port
    }

    lifecycle {
        ignore_changes = [desired_count]
    }

    # Rollback when deployment fails
    deployment_circuit_breaker {
        enable = true
        rollback = true
    }

    depends_on = [aws_lb_listener.http]
}

# ECS Service Auto Scaling Target
resource "aws_appautoscaling_target" "ecs" {
    max_capacity = 6
    min_capacity = 2

    resource_id = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.app.name}"

    scalable_dimension = "ecs:service:DesiredCount"
    service_namespace = "ecs"
}

# ECS Service CPU Auto Scaling Policy
resource "aws_appautoscaling_policy" "ecs_cpu" {
    name = "${var.project}-cpu-scaling"

    policy_type = "TargetTrackingScaling"

    resource_id = aws_appautoscaling_target.ecs.resource_id

    scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
    service_namespace = aws_appautoscaling_target.ecs.service_namespace

    target_tracking_scaling_policy_configuration {
        target_value = 60

        predefined_metric_specification {
            predefined_metric_type = "ECSServiceAverageCPUUtilization"
        }

        scale_out_cooldown = 60
        scale_in_cooldown = 300
    }
}