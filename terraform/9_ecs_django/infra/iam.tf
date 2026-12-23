# file: iam.tf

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
    name = "${var.project}-ecs-task-exe-role"
    assume_role_policy = data.aws_iam_policy_document.task_execution_assume.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
    role = aws_iam_role.task_execution.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


# IAM role for ECS to retrieve Secrets and SSM parameters
data "aws_iam_policy_document" "task_execution_secrets" {
    # Allow access to AWS Secrets Manager
    statement {
        effect = "Allow"
        actions = ["secretsmanager:GetSecretValue"]
        resources = [
            aws_secretsmanager_secret.django_secret_key.arn,
            aws_secretsmanager_secret.db.arn
        ]
    }

    # Allow access to AWS SSM
    statement {
        effect = "Allow"
        actions = ["ssm:GetParameters"]
        resources = [
            aws_ssm_parameter.django_debug.arn,
            aws_ssm_parameter.db_name.arn,
            aws_ssm_parameter.db_host.arn,
            aws_ssm_parameter.db_port.arn,
            aws_ssm_parameter.alb_dns_name.arn
        ]
    }
}

resource "aws_iam_role_policy" "task_execution_secrets" {
    name = "${var.project}-task-exe-policy-secrets"
    role = aws_iam_role.task_execution.id
    policy = data.aws_iam_policy_document.task_execution_secrets.json
}