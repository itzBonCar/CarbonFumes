resource "aws_s3_bucket" "tfstate" {
  bucket = "carbon-redis-tfstate"
}

# ===== VPC =====
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "carbon-vpc"
  }
}

# ===== SUBNETS =====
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

# ===== SECURITY GROUPS =====
resource "aws_security_group" "alb_sg" {
  name        = "alb-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP traffic from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "alb-sg"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "Security group for application servers"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow HTTP traffic from anywhere"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }
  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "app-sg"
  }
}

resource "aws_security_group" "redis_sg" {
  name        = "redis-sg"
  description = "Security group for Redis server"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Allow Redis traffic from application servers"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  ingress {
    description     = "SSH from Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion_sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "redis-sg"
  }
}

resource "aws_security_group" "bastion_sg" {
  name        = "bastion-sg"
  description = "Security group for Bastion host"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "bastion-sg"
  }
}

# ===== INTERNET GATEWAY =====
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

# ===== NAT GATEWAY =====
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public1.id
}

# ===== ROUTE TABLES =====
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

# ===== ROUTE TABLE ASSOCIATIONS =====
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

# ===== LAUNCH TEMPLATE =====
resource "aws_launch_template" "app" {
  name_prefix            = "app-template"
  image_id               = "ami-091138d0f0d41ff90"
  instance_type          = "t3.micro"
  key_name               = "super-ot-kp"
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  depends_on             = [aws_nat_gateway.nat]

  user_data = base64encode(<<-EOF
#!/bin/bash

sudo apt update -y
sudo apt install -y nodejs npm

mkdir -p /app
cd /app

npm init -y
npm install ioredis

cat > server.js <<'NODE'
const http = require('http');
const Redis = require('ioredis');

const redis = new Redis({
  host: '10.0.8.8',
  port: 6379
});

function getIP(req) {
  return (
    req.headers['x-forwarded-for'] ||
    req.socket.remoteAddress ||
    'unknown'
  );
}

http.createServer(async (req, res) => {

  const ip = getIP(req);

  if (req.url === '/health') {
    return res.end('OK');
  }

  // LEADERBOARD
  if (req.url === '/leaderboard') {

    await redis.zincrby(
      'leaderboard',
      1,
      ip
    );

    const data = await redis.zrevrange(
      'leaderboard',
      0,
      9,
      'WITHSCORES'
    );

    return res.end(
      JSON.stringify(data, null, 2)
    );
  }

  // CACHE
  if (req.url === '/cache') {

    const cached =
      await redis.get('expensive_data');

    if (cached) {
      return res.end(
        'CACHE HIT\n' + cached
      );
    }

    await new Promise(
      r => setTimeout(r, 5000)
    );

    const result =
      'Generated at ' +
      new Date().toISOString();

    await redis.set(
      'expensive_data',
      result,
      'EX',
      60
    );

    return res.end(
      'CACHE MISS\n' + result
    );
  }

  // SESSION STORE
  if (req.url === '/session') {

    const sessionId =
      Math.random()
        .toString(36)
        .substring(2);

    await redis.set(
      'session:' + sessionId,
      JSON.stringify({
        user: 'yuvraj',
        created: Date.now()
      }),
      'EX',
      300
    );

    return res.end(
      'Session Created: ' +
      sessionId
    );
  }

  // RATE LIMITER
  if (req.url === '/ratelimit') {

    const key =
      'rate:' + ip;

    const count =
      await redis.incr(key);

    if (count === 1) {
      await redis.expire(
        key,
        60
      );
    }

    if (count > 10) {
      return res.end(
        'RATE LIMIT EXCEEDED'
      );
    }

    return res.end(
      'Request ' +
      count +
      '/10'
    );
  }

  // PUB SUB
  /*
  if (req.url === '/publish') {

    await redis.publish(
      'events',
      'Visitor from ' + ip
    );

    return res.end(
      'Published'
    );
  }
  */

  // VISITOR COUNTER
  const count =
    await redis.incr(
      'visitor_count'
    );

  res.end(
    'Visitors: ' + count
  );

}).listen(3000, '0.0.0.0');
NODE

nohup node server.js > app.log 2>&1 &
EOF
  )
}

# ===== INSTANCES =====
resource "aws_instance" "bastion" {
  ami                    = "ami-091138d0f0d41ff90"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public1.id
  key_name               = "super-ot-kp"
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  tags = {
    Name = "bastion-host"
  }
}

resource "aws_instance" "redis" {
  ami                    = "ami-091138d0f0d41ff90"
  instance_type          = "t3.small"
  key_name               = "super-ot-kp"
  subnet_id              = aws_subnet.middleware_private1.id
  private_ip             = "10.0.8.8"
  vpc_security_group_ids = [aws_security_group.redis_sg.id]
  tags = {
    Name = "redis-server"
  }
  depends_on = [aws_nat_gateway.nat]
  user_data  = <<EOF
#!/bin/bash

sudo apt update -y
sudo apt install redis-server -y

sudo sed -i 's/bind 127.0.0.1/bind 0.0.0.0/' /etc/redis/redis.conf
sudo sed -i 's/^protected-mode yes/protected-mode no/' /etc/redis/redis.conf

sudo systemctl enable redis-server
sudo systemctl restart redis-server
EOF
}

# ===== LOAD BALANCER =====
resource "aws_lb" "alb" {
  name               = "carbon-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public1.id, aws_subnet.public2.id]

  tags = {
    Name = "carbon-alb"
  }
}

resource "aws_lb_target_group" "tg" {
  name     = "carbon-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  health_check {
    path = "/"
  }
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# ===== AUTO SCALING GROUP =====
resource "aws_autoscaling_group" "app_asg" {
  name                = "app-asg"
  max_size            = 3
  min_size            = 1
  desired_capacity    = 2
  vpc_zone_identifier = [aws_subnet.application_private1.id, aws_subnet.application_private2.id]
  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_attachment" "asg_attach" {

  autoscaling_group_name = aws_autoscaling_group.app_asg.id
  lb_target_group_arn    = aws_lb_target_group.tg.arn
}

