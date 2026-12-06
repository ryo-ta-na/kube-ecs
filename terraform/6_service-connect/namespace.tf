# file: namespace.tf

resource "aws_service_discovery_http_namespace" "main" {
    name = var.project
    description = "Service Connect namespace for ${var.project}"
}