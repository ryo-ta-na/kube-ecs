# file: alb.tf

# ALB SG
resource "aws_security_group" "alb" {
    name = "${var.project}-alb"
    description = "Allow HTTP from the Internet"
    vpc_id = aws_vpc.main.id

    tags = {
        Name = "${var.project}-alb"
    }
}

# Ingress Rule for ALB SG
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
    security_group_id = aws_security_group.alb.id
    cidr_ipv4 = "0.0.0.0/0"
    from_port = 80
    to_port = 80
    ip_protocol = "tcp"
}

# Ingress Rule for ALB SG (green)
resource "aws_vpc_security_group_ingress_rule" "alb_test" {
    security_group_id = aws_security_group.alb.id
    cidr_ipv4 = "0.0.0.0/0"
    from_port = var.test_listener_port
    to_port = var.test_listener_port
    ip_protocol = "tcp"
}

# Egress Rule for ALB SG
resource "aws_vpc_security_group_egress_rule" "alb_all" {
    security_group_id = aws_security_group.alb.id
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "-1"
}

# ALB
resource "aws_lb" "main" {
    name = "${var.project}-alb"
    load_balancer_type = "application"
    security_groups = [aws_security_group.alb.id]
    subnets = aws_subnet.public[*].id
}

# Target Group (Blue)
resource "aws_lb_target_group" "blue" {
    name = "${var.project}-blue"
    target_type = "ip"
    port = var.container_port
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id

    # Default: 300 secs
    deregistration_delay = 30

    health_check {
        path = "/"
        interval = 15
        timeout = 5
        healthy_threshold = 2
        unhealthy_threshold = 2
        matcher = "200"
    }
}

# Target Group (Green)
resource "aws_lb_target_group" "green" {
    name = "${var.project}-green"
    target_type = "ip"
    port = var.container_port
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id

    # Default: 300 secs
    deregistration_delay = 30

    health_check {
        path = "/"
        interval = 15
        timeout = 5
        healthy_threshold = 2
        unhealthy_threshold = 2
        matcher = "200"
    }
}

# Listener on ALB (blue)
resource "aws_lb_listener" "production" {
    load_balancer_arn = aws_lb.main.arn
    port = 80
    protocol = "HTTP"

    default_action {
        type = "fixed-response"

        fixed_response {
            content_type = "text/plain"
            message_body = "no route\n"
            status_code = "404"
        }
    }
}

# Listener rule on ALB (blue)
resource "aws_lb_listener_rule" "production" {
    listener_arn = aws_lb_listener.production.arn
    priority = 100

    action {
        type = "forward"
        target_group_arn = aws_lb_target_group.blue.arn
    }

    condition {
        path_pattern {
            values = ["/*"]
        }
    }

    # Make Terraform ignore chagnes on listener rules
    lifecycle {
        ignore_changes = [action]
    }
}

# Listener on ALB (green)
resource "aws_lb_listener" "test" {
    load_balancer_arn = aws_lb.main.arn
    port = var.test_listener_port
    protocol = "HTTP"

    default_action {
        type = "fixed-response"

        fixed_response {
            content_type = "text/plain"
            message_body = "no route\n"
            status_code = "404"
        }
    }
}

# Listener rule on ALB (green)
resource "aws_lb_listener_rule" "test" {
    listener_arn = aws_lb_listener.test.arn
    priority = 100

    action {
        type = "forward"
        target_group_arn = aws_lb_target_group.green.arn
    }

    condition {
        path_pattern {
            values = ["/*"]
        }
    }

    # Make Terraform ignore chagnes on listener rules
    lifecycle {
        ignore_changes = [action]
    }
}