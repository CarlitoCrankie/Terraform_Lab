# ── PUBLIC ROUTE TABLE ────────────────────────────────────────────────────────

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.data_platform.id

  # All unknown traffic goes to the Internet Gateway.
  # "Unknown" means anything not matching 10.0.0.0/16 (local VPC traffic).
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.data_platform.id
  }

  tags = merge(local.common_tags, {
    Name = "public-route-table"
  })
}

# Associate public route table with the public subnet
resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public.id
}

# ── PRIVATE ROUTE TABLE ───────────────────────────────────────────────────────

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.data_platform.id

  tags = merge(local.common_tags, {
    Name = "private-route-table"
  })
}

# The NAT route is added separately and conditionally.
# We cannot put it inline in the route table block above because
# it only exists when create_nat_gateway = true.
# Mixing conditional and non-conditional routes in one block causes
# Terraform to error when the NAT does not exist.
resource "aws_route" "private_nat" {
  count = var.create_nat_gateway ? 1 : 0

  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.data_platform[0].id
}

# Associate private route table with BOTH private subnets
resource "aws_route_table_association" "private_1a" {
  subnet_id      = aws_subnet.private_1a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_1b" {
  subnet_id      = aws_subnet.private_1b.id
  route_table_id = aws_route_table.private.id
}