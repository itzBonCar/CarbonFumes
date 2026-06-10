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

http.createServer(async (req,res) => {

  const count = await redis.incr('visitor_count');

  res.end('Visitors: ' + count);

}).listen(3000, '0.0.0.0');
NODE

node server.js > app.log 2>&1 &
EOF
)
}