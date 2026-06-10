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