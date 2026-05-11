# ── S3 GATEWAY ENDPOINT ───────────────────────────────────────────────────────

# Gateway endpoints are FREE and work by adding a route
# to the specified route tables. Private resources reach S3
# directly through AWS's internal network — no NAT needed.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.data_platform.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  # Only add to the private route table.
  # Private resources are the ones that benefit —
  # public resources already have direct internet access.
  route_table_ids = [aws_route_table.private.id]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-s3-endpoint"
  })
}

# ── DYNAMODB GATEWAY ENDPOINT ─────────────────────────────────────────────────

# Same pattern as S3 — free Gateway endpoint.
# Private resources can reach DynamoDB without touching the NAT Gateway.
resource "aws_vpc_endpoint" "dynamodb" {
  vpc_id            = aws_vpc.data_platform.id
  service_name      = "com.amazonaws.${var.aws_region}.dynamodb"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [aws_route_table.private.id]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-dynamodb-endpoint"
  })
}

# ── SECRETS MANAGER INTERFACE ENDPOINT ────────────────────────────────────────

# Interface endpoints work differently from Gateway endpoints.
# They create an Elastic Network Interface (ENI) inside your subnet
# with a private IP address. Traffic to Secrets Manager goes to
# that ENI instead of out through the internet.
# Cost: ~$7/month per AZ — still far cheaper than NAT for this traffic.
resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id              = aws_vpc.data_platform.id
  service_name        = "com.amazonaws.${var.aws_region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  # Interface endpoints live inside subnets — place in both
  # private subnets for redundancy across availability zones.
  subnet_ids = [
    aws_subnet.private_1a.id,
    aws_subnet.private_1b.id
  ]

  # Only compute resources need to access Secrets Manager.
  # Databases don't fetch their own credentials.
  security_group_ids = [aws_security_group.private_compute.id]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-secretsmanager-endpoint"
  })
}