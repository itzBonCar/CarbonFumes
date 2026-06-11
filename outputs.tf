output "alb_dns" {
  value = aws_lb.alb.dns_name
}

output "redis_private_ip" {
  value = aws_instance.redis.private_ip
}