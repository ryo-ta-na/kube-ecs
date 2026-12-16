# file: outputs.tf

output "github_actions_role_arn" {
    description = "GitHub Actions workflow references this one"
    value = aws_iam_role.github_actions.arn
}

output "ecr_repository_url" {
    description = "ECR repository"
    value = aws_ecr_repository.app.ecr_repository_url
}

output "expected_sub_claim" {
    description = "The subject claim that Trust policy references"
    value = var.github_sub_claim
}