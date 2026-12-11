# file: oidc.tf

# resource "aws_iam_openid_connect_provider" "github" {
#     url = "https://token.actions.githubusercontent.com"
#     client_id_list = ["sts.amazonaws.com"]
# }

# Use an existing identity provider
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

resource "aws_iam_role" "github_actions_ecs-book" {
    name = "${var.project}-github-actions-ecs-book"

    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Effect = "Allow"
            Principal = {Federated = data.aws_iam_openid_connect_provider.github.arn }
            Action = "sts:AssumeRoleWithWebIdentity"
            Condition = {
                StringEquals = {
                    "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"

                    # New format from 15 July 2026 onwards
                    "token.actions.githubusercontent.com:sub" = var.github_sub_claim
                }
            }
        }]
    })
}

resource "aws_iam_role_policy_attachment" "github_actions_ecs-book" {
    role = aws_iam_role.github_actions_ecs-book.name
    policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}