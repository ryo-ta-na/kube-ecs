# file: vpc.tf

# # Available AZs
# data "aws_availability_zones" "available" {
#     state = "available"
# }

# VPC
resource "aws_vpc" "main" {
    cidr_block = var.cidr_block
    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
        Name = var.project
    }
}

# IGW
resource "aws_internet_gateway" "main" {
    vpc_id = aws_vpc.main.id

    tags = {
        Name = var.project
    }
}

# Two public subnets
resource "aws_subnet" "public" {
    for_each = {
        for index, cidr in var.public_subnets :
        "public-${index + 1}" => {
            cidr = cidr
            az   = var.azs[index]
        }
    }

    vpc_id                  = aws_vpc.main.id
    cidr_block              = each.value.cidr
    availability_zone       = each.value.az
    map_public_ip_on_launch = true

    tags = {
        Name = "${var.project}-${each.key}"
        Type = "Public"
    }
}

# Two private subnets for ECS Tasks
resource "aws_subnet" "private_ecs_task" {
    for_each = {
        for index, cidr in var.private_ecs_task_subnets :
        "private-ecs-task-${index + 1}" => {
            cidr = cidr
            az   = var.azs[index]
        }
  }

    vpc_id                  = aws_vpc.main.id
    cidr_block              = each.value.cidr
    availability_zone       = each.value.az
    map_public_ip_on_launch = false

    tags = {
        Name = "${var.project}-${each.key}"
        Type = "Private"
  }
}


# Two DB subnets
resource "aws_subnet" "private_db" {
    for_each = {
        for index, cidr in var.database_subnets :
        "private-db-${index + 1}" => {
            cidr = cidr
            az   = var.azs[index]
        }
    }

    vpc_id                  = aws_vpc.main.id
    cidr_block              = each.value.cidr
    availability_zone       = each.value.az
    map_public_ip_on_launch = false

    tags = {
        Name = "${var.project}-${each.key}"
        Type = "Private"
    }
}

# Public route Table
resource "aws_route_table" "public" {
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.main.id
    }

    tags = {
        Name = "${var.project}-public"
    }
}

# Public route Table Association
resource "aws_route_table_association" "public" {
    for_each = aws_subnet.public

    subnet_id      = each.value.id
    route_table_id = aws_route_table.public.id
}

# EIPs for NGWs
resource "aws_eip" "nat" {
    for_each = aws_subnet.public

    domain = "vpc"

    tags = {
        Name = "${var.project}-${each.key}-nat-eip"
    }
}

# NGWs: one NGW per one public subnet
resource "aws_nat_gateway" "main" {
    for_each = aws_subnet.public

    allocation_id = aws_eip.nat[each.key].id
    subnet_id = each.value.id

    tags = {
        Name = "${var.project}-${each.key}-ngw"
    }

    depends_on = [
        aws_internet_gateway.main
    ]
}

# Private route tables: one per AZ
resource "aws_route_table" "private_ecs" {
    for_each = aws_subnet.private_ecs_task

    vpc_id = aws_vpc.main.id

    tags = {
        Name = "${var.project}-${each.key}-rt"
        Type = "Private-ECS"
    }
}

# Route ECS egress traffic to NGW in the same AZ
resource "aws_route" "ecs_nat" {
    for_each = aws_subnet.private_ecs_task

    route_table_id = aws_route_table.private_ecs[each.key].id
    destination_cidr_block = "0.0.0.0/0"

    nat_gateway_id = aws_nat_gateway.main[
        replace(each.key, "private-ecs-task-", "public-")
    ].id
}

# Associate ECS private subnets with private route tables
resource "aws_route_table_association" "private_ecs" {
    for_each = aws_subnet.private_ecs_task

    subnet_id = each.value.id
    route_table_id = aws_route_table.private_ecs[each.key].id
}

# A route table for DB subnets
resource "aws_route_table" "private_db" {
    vpc_id = aws_vpc.main.id

    tags = {
        Name = "${var.project}-private-db-rt"
    }
}

# Associate DB subnets with DB route table
resource "aws_route_table_association" "private_db" {
    for_each = aws_subnet.private_db

    subnet_id = each.value.id
    route_table_id = aws_route_table.private_db.id
}