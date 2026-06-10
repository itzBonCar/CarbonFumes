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

sudo systemctl restart redis-server
EOF

}