# file: modules/ecs-service/outputs.tf

output "service_name" {
    description = "The name of ECS Service"
    value = "aws_ecs_service.this.name
}

output "task_definition_arn" {
    description = "Task definition ARN"
    value = aws_ecs_task_definition.this.arn
}