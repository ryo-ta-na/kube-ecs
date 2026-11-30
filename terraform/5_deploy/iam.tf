# file: iam.tf

data "aws_iam_policy_management" "ecs_deploy_assume" {
    statement {
        actions = ["sts:AssumeRole"]

        principals {
            type = "Service"
            identifies = ["ecs.amazonaws.com"]
        }
    }
}

resource "aws_iam_role" "ecs_deploy" {
    name = "&{var.project}-ecs-deploy"
    assume_role_policy = data.aws_iam_policy_document.ecs_deploy_assume.json
}

resource "aws_iam_role_policy_attachment" "ecs_deploy" {
    role = aws_iam_role.ecs_deploy.name
    policy_arn = "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers"
}