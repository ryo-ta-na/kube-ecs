# file: variables.tf
variable "region" {
    description = "The region in which you create aws resources"
    type = string
    default = "ap-northeast-1"
}

variable "alert_email" {
    description = "The destination email address for budget alerts"
    type = string
}

variable "monthly_budget_usd" {
    description = "Monthly budget (USD)"
    type = string
    default = "20"
}

variable daily_budget_usd {
    description = "Daily budget (USD)"
    type = string
    default = "3"
}