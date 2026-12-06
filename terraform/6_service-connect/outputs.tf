# file: outputs.tf

output "alb_dns_name" {
    description = "ALB DNS name"
    value = aws_lb.main.dns_name
}

output "ecr_repository_url" {
    description = "Docker push destination URL"
    value = aws_ecr_repository.app.repository_url
}