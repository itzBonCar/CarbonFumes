resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table" "application_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "application-rt"
  }
}

resource "aws_route_table" "middleware_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "middleware-rt"
  }
}




resource "aws_route_table_association" "public_rt1" {
  subnet_id      = aws_subnet.public1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_rt2" {
  subnet_id      = aws_subnet.public2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "application_rt1" {
  subnet_id      = aws_subnet.application_private1.id
  route_table_id = aws_route_table.application_rt.id
}

resource "aws_route_table_association" "application_rt2" {
  subnet_id      = aws_subnet.application_private2.id
  route_table_id = aws_route_table.application_rt.id
}

resource "aws_route_table_association" "middleware_rt1" {
  subnet_id      = aws_subnet.middleware_private1.id
  route_table_id = aws_route_table.middleware_rt.id
}

resource "aws_route_table_association" "middleware_rt2" {
  subnet_id      = aws_subnet.middleware_private2.id
  route_table_id = aws_route_table.middleware_rt.id
}