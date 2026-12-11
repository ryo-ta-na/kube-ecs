# file: variables.tf

variable "region" {
    description = "The region in which you create AWS resources"
    type = string
    default = "ap-northeast-1"
}

variable "project" {
    description = "Prefix for resource names"
    type = string
    default = "ecs-book"
}

variable "container_port" {
    description = "Listening port number on containers"
    type = number
    default = 8080
}

variable "github_sub_claim" {
    description = <<-EOT
        sub claim that is compared and verified by Trust policy
        To see your sub claim value, run:
            gh api repos/<owner>/<repo>/actions/oidc/customization/sub
        Add ":ref:refs/heads/main" at the end
        EOT

    type = string
    default = "repo:ryo-ta-na@39116165/kube-ecs@1467424635:ref:refs/heads/main"
}