# ---------- public ----------
resource "aws_subnet" "public_0" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.public_0.cidr_block
  availability_zone = local.subnet.public_0.availability_zone

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet.public_0.name}"
  }
}

resource "aws_subnet" "public_1" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.public_1.cidr_block
  availability_zone = local.subnet.public_1.availability_zone

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet.public_1.name}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.namespace}-rtb-public"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public_0" {
  subnet_id      = aws_subnet.public_0.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# ---------- private ----------
resource "aws_subnet" "private_0" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.private_0.cidr_block
  availability_zone = local.subnet.private_0.availability_zone

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet.private_0.name}"
  }
}

resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.subnet.private_1.cidr_block
  availability_zone = local.subnet.private_1.availability_zone

  tags = {
    Name = "${local.namespace}-subnet-${local.subnet.private_1.name}"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "${local.namespace}-rtb-private"
  }
}

resource "aws_route_table_association" "private_0" {
  subnet_id      = aws_subnet.private_0.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}
