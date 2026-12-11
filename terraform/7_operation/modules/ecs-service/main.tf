# file: modules/ecs-service/main.tf

resource "aws_ecs_task_definition" "this" {
    family = "${var.projet}-${var.name}"
    network_module = "awsvpc"
    requires_compatibilities = ["FARGATE"]

    cpu = var.cpu
    memory = var.memory

    execution_role_arn = var.execution_role_arn

    runtime_platform {
        cpu_architecture = var.cpu_architecture
        operating_system_family = "LINUX"
    }

    container_definitions = jsonencode([
        {
            name = var.name
            image = var.image
            essential = true

            portMappings = [
                {
                    name = var.name
                    containerPort = var.container_port
                    protocol = "tcp"
                }
            ]

            logConfiguration = {
                logDriver = "awslogs"
                options = {
                    "awslogs-group" = var.log_group_name
                    "awslogs-region" = var.region
                    "awslogs-stream-prefix" = var.name
                }
            }
        }
    ])
}

resource "aws_ecs_service" "this" {
    name = "${var.projet}-${var.name}"
    cluster = var.cluster_id
    task_definition = aws_ecs_task_definition.this.arn
    desired_count = var.desired_count

    launch_type = length(var.capacity_provider_strategy) == 0 ? "FARGATE" : null

    dynamic "capacity_provider_strategy" {
        for_each = var.capacity_provider_strategy

        content {
            capacity_provider = capacity_provider_strategy.value.capacity_provider
            weight = capacity_provider_strategy.value.weight
            base = capacity_provider_strategy.value.base
        }
    }

    network_configuration {
        subnets = var.subnet_ids
        security_groups = var.security_group_ids
        assign_public_ip = var.assign_public_ip
    }

    deployment_circuit_breaker {
        enable = true
        rollback = true
    }
}