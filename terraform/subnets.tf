resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.16.0/22"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.20.0/22"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-2"
  }
}

resource "aws_subnet" "application_private1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.0.0/22"
  availability_zone = "us-east-1a"

  tags = {
    Name = "application-private-subnet-1"
  }
}

resource "aws_subnet" "application_private2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.4.0/22"
  availability_zone = "us-east-1b"

  tags = {
    Name = "application-private-subnet-2"
  }
}

resource "aws_subnet" "middleware_private1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.8.0/22"
  availability_zone = "us-east-1a"

  tags = {
    Name = "middleware-private-subnet-1"
  }
}

resource "aws_subnet" "middleware_private2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/22"
  availability_zone = "us-east-1b"

  tags = {
    Name = "middleware-private-subnet-2"
  }
}