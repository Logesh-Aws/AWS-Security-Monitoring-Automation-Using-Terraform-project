output "vpc_id" {
  value = aws_vpc.monitoring_vpc.id
}

output "ec2_instance_id" {
  value = aws_instance.monitoring_server.id
}

output "ec2_public_ip" {
  value = aws_instance.monitoring_server.public_ip
}