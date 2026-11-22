# file: budget.tf
resource "aws_budgets_budget" "monthly" {
    name = "ecs-book-monthly"
    budget_type = "COST"
    time_unit = "MONTHLY"

    limit_amount = var.monthly_budget_usd
    limit_unit = "USD"

    # Notify when billing exceeds 80% of the budget
    notification {
        comparison_operator = "GREATER_THAN"
        threshold = 80
        threshold_type = "PERCENTAGE"
        notification_type = "ACTUAL"
        subscriber_email_addresses = [var.alert_email]
    }

    # Prediction
    notification {
        comparison_operator = "GREATER_THAN"
        threshold = 100
        threshold_type = "PERCENTAGE"
        notification_type = "FORECASTED"
        subscriber_email_addresses = [var.alert_email]
    }
}

resource "aws_budgets_budget" "daily" {
    name = "ecs-book-daily"
    budget_type = "COST"
    time_unit = "DAILY"

    limit_amount = var.daily_budget_usd
    limit_unit = "USD"

    notification {
        comparison_operator = "GREATER_THAN"
        threshold = 100
        threshold_type = "PERCENTAGE"
        notification_type = "ACTUAL"
        subscriber_email_addresses = [var.alert_email]
    }
}