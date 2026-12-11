# file: modules/network/outputs.tf

output "vpc_id" {
    description = "VPC ID"
    value = aws_vpc.main.id
}

output "public_subnet_ids" {
    description = "Public subnet ids"
    value = aws_subnet.public[*].id
}