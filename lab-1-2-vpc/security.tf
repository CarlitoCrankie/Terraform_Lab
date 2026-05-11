# ── SECURITY GROUP 1: PUBLIC NAT ──────────────────────────────────────────────

resource "aws_security_group" "public_nat" {
  name        = "sq-public-nat"
  description = "Security group for public subnet. Allows HTTPS inbound only."
  vpc_id      = aws_vpc.data_platform.id

  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "sq-public-nat"
  })
}

# ── SECURITY GROUP 2: PRIVATE COMPUTE ─────────────────────────────────────────

resource "aws_security_group" "private_compute" {
  name        = "sq-private-compute"
  description = "Security group for compute resources (EC2, Lambda, Glue) in private subnets."
  vpc_id      = aws_vpc.data_platform.id

  # Rule 1: Allow all traffic from within this same security group.
  # This lets compute resources talk to each other —
  # e.g. app server A can reach app server B.
  ingress {
    description = "Allow all traffic from within this security group"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }


  ingress {
    description     = "Allow all traffic from public security group"
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    security_groups = [aws_security_group.public_nat.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "sq-private-compute"
  })
}

# ── SECURITY GROUP 3: PRIVATE DATABASE ────────────────────────────────────────

# This SG is created last because it references sq-private-compute.
# Terraform handles the ordering automatically via the reference.
resource "aws_security_group" "private_db" {
  name        = "sq-private-db"
  description = "Security group for RDS databases. Only allows DB ports from compute layer."
  vpc_id      = aws_vpc.data_platform.id

  ingress {
    description     = "MySQL from compute security group"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.private_compute.id]
  }

  ingress {
    description     = "PostgreSQL from compute security group"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.private_compute.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "sq-private-db"
  })
}