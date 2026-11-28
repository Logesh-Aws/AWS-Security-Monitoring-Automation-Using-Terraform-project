
resource "aws_iam_role" "ec2_ssm_role" {
  name = "terraform-lab-ec2-ssm-role"
  path = "/terraform-lab/"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm_profile" {
  name = "terraform-lab-ec2-ssm-profile"
  path = "/terraform-lab/"
  role = aws_iam_role.ec2_ssm_role.name
}