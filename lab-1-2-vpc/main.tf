# ── VPC ───────────────────────────────────────────────────────────────────────

resource "aws_vpc" "data_platform" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

# ── SUBNETS ───────────────────────────────────────────────────────────────────

# Public subnet
resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.data_platform.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = local.az_1a
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "public-subnet-1a"
    Type = "public"
  })
}

# Private subnet 1a
resource "aws_subnet" "private_1a" {
  vpc_id            = aws_vpc.data_platform.id
  cidr_block        = var.private_subnet_1a_cidr
  availability_zone = local.az_1a

  tags = merge(local.common_tags, {
    Name = "private-subnet-1a"
    Type = "private"
    Tier = "database"
  })
}

# Private subnet 1b
resource "aws_subnet" "private_1b" {
  vpc_id            = aws_vpc.data_platform.id
  cidr_block        = var.private_subnet_1b_cidr
  availability_zone = local.az_1b

  tags = merge(local.common_tags, {
    Name = "private-subnet-1b"
    Type = "private"
    Tier = "compute"
  })
}

# ── INTERNET GATEWAY ──────────────────────────────────────────────────────────

resource "aws_internet_gateway" "data_platform" {
  vpc_id = aws_vpc.data_platform.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-igw"
  })
}