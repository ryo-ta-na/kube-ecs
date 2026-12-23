# file: ecr.tf

resource "aws_ecr_repository" "app" {
    name = "${var.project}-ecr-repo"

    # Allow deletion when ECR repositories still contain Docker images inside
    force_delete = true

    image_scanning_configuration {
        scan_on_push = true
    }
}