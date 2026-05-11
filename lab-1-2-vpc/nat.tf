# ── ELASTIC IP ────────────────────────────────────────────────────────────────

# NAT Gateway needs a static public IP.
# count = 1 when create_nat_gateway is true, 0 when false.
resource "aws_eip" "nat" {
  count  = var.create_nat_gateway ? 1 : 0
  domain = "vpc"

  # Must wait for the IGW to exist before allocating
  # otherwise the EIP has nowhere to route through
  depends_on = [aws_internet_gateway.data_platform]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat-eip"
  })
}

# ── NAT GATEWAY ───────────────────────────────────────────────────────────────

resource "aws_nat_gateway" "data_platform" {
  count         = var.create_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public_1a.id

  # NAT Gateway MUST be in the PUBLIC subnet.
  # It needs a direct path to the Internet Gateway.
  # If placed in a private subnet it cannot reach the internet.

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat"
  })

  # Best practice: ensure IGW is fully attached before creating NAT
  depends_on = [aws_internet_gateway.data_platform]
}