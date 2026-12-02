# file: iam.tf

# ECS Task Execution Role
data "aws_iam_policy_document" "task_execution_assume" {
    statement {
        actions = ["sts:AssumeRole"]

        principals {
            type = "Service"
            identifiers = ["ecs-tasks.amazonaws.com"]
        }
    }
}

resource "aws_iam_role" "task_execution" {
    name = "${var.project}-task-execution"
    assume_role_policy = data.aws_iam_policy_document.task_execution_assume.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
    role = aws_iam_role.task_execution.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# An IAM role for ECS to manage ALB
data "aws_iam_policy_document" "ecs_deploy_assume" {
    statement {
        actions = ["sts:AssumeRole"]

        principals {
            type = "Service"
            identifiers = ["ecs.amazonaws.com"]
        }
    }
}

resource "aws_iam_role" "ecs_deploy" {
    name = "${var.project}-ecs-deploy"
    assume_role_policy = data.aws_iam_policy_document.ecs_deploy_assume.json
}

resource "aws_iam_role_policy_attachment" "ecs_deploy" {
    role = aws_iam_role.ecs_deploy.name
    policy_arn = "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers"
}