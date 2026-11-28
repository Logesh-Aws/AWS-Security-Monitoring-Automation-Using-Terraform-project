
resource "aws_security_group" "monitoring_sg" {
  name        = "monitoring-ec2-sg"
  description = "Security group for AWS monitoring lab"
  vpc_id      = aws_vpc.monitoring_vpc.id

  # SSH access - restrict to your public IP
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["129.41.58.22/32"]
  }

  # HTTP access
  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "monitoring-ec2-sg"
  }
}
