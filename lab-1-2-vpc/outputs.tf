# ── VPC ───────────────────────────────────────────────────────────────────────
output "vpc_id" {
  description = "ID of the data platform VPC"
  value       = aws_vpc.data_platform.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.data_platform.cidr_block
}

# ── SUBNETS ───────────────────────────────────────────────────────────────────
output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public_1a.id
}

output "private_subnet_1a_id" {
  description = "ID of private subnet 1a (databases)"
  value       = aws_subnet.private_1a.id
}

output "private_subnet_1b_id" {
  description = "ID of private subnet 1b (compute)"
  value       = aws_subnet.private_1b.id
}

# ── GATEWAYS ──────────────────────────────────────────────────────────────────
output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.data_platform.id
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway (null when create_nat_gateway = false)"
  value       = var.create_nat_gateway ? aws_nat_gateway.data_platform[0].id : null
}

output "nat_gateway_public_ip" {
  description = "Public IP of the NAT Gateway (null when create_nat_gateway = false)"
  value       = var.create_nat_gateway ? aws_eip.nat[0].public_ip : null
}

# ── ROUTE TABLES ──────────────────────────────────────────────────────────────
output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = aws_route_table.private.id
}

# ── SECURITY GROUPS ───────────────────────────────────────────────────────────
output "sq_public_nat_id" {
  description = "ID of the public NAT security group"
  value       = aws_security_group.public_nat.id
}

output "sq_private_compute_id" {
  description = "ID of the private compute security group"
  value       = aws_security_group.private_compute.id
}

output "sq_private_db_id" {
  description = "ID of the private database security group"
  value       = aws_security_group.private_db.id
}

# ── VPC ENDPOINTS ─────────────────────────────────────────────────────────────
output "s3_endpoint_id" {
  description = "ID of the S3 Gateway endpoint"
  value       = aws_vpc_endpoint.s3.id
}

output "dynamodb_endpoint_id" {
  description = "ID of the DynamoDB Gateway endpoint"
  value       = aws_vpc_endpoint.dynamodb.id
}

output "secretsmanager_endpoint_id" {
  description = "ID of the Secrets Manager Interface endpoint"
  value       = aws_vpc_endpoint.secretsmanager.id
}