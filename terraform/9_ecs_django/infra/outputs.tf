# file: outputs.tf

# ALB DNS name
output "alb_dns_name" {
    description = "ALB DNS name"
    value = aws_lb.main.dns_name
}

# ECR repository name
output "ecr_repository_url" {
    description = "Docker push destination URL"
    value = aws_ecr_repository.app.repository_url
}

# VPC and subnets
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = {
    for name, subnet in aws_subnet.public :
    name => subnet.id
  }
}

output "private_ecs_subnet_ids" {
  value = {
    for name, subnet in aws_subnet.private_ecs_task :
    name => subnet.id
  }
}

output "private_db_subnet_ids" {
  value = {
    for name, subnet in aws_subnet.private_db :
    name => subnet.id
  }
}

# NGWs
output "nat_gateway_ids" {
  value = {
    for name, nat in aws_nat_gateway.main :
    name => nat.id
  }
}

output "nat_gateway_public_ips" {
    value = {
        for name, eip in aws_eip.nat :
        name => eip.public_ip
    }
}

# DB
output "rds_endpoint" {
    description = "RDS database endpoint"
    value       = aws_db_instance.main.endpoint
}

output "rds_address" {
    description = "RDS database hostname"
    value       = aws_db_instance.main.address
}


# Used to start a One-off ECS Task
output "task_subnet_ids" {
    value = join(",", values(aws_subnet.private_ecs_task)[*].id)
}

output "task_sg_id" {
    value = aws_security_group.task.id
}