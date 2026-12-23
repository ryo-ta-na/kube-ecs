# file: alb.tf

# ALB SG
resource "aws_security_group" "alb" {
    name = "${var.project}-alb-sg"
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
    subnets = values(aws_subnet.public)[*].id
}

# Target Group
resource "aws_lb_target_group" "app" {
    name = "${var.project}-alb-tg"
    target_type = "ip"
    port = var.container_port
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id

    # Default: 300 secs
    deregistration_delay = 30

    health_check {
        path = "/health/"
        interval = 15
        timeout = 5
        healthy_threshold = 2
        unhealthy_threshold = 2
        matcher = "200"
    }
}

# Listener on ALB
resource "aws_lb_listener" "http" {
    load_balancer_arn = aws_lb.main.arn
    port = 80
    protocol = "HTTP"

    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.app.arn
    }
}