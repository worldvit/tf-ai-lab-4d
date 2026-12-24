# 기본 VPC와 서브넷, 최신 Amazon Linux 2023 AMI를 읽어 온다
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# 웹용 보안 그룹: 80번만 열고, 규칙은 별도 리소스로 둔다
resource "aws_security_group" "web" {
  name_prefix = "${var.name_prefix}-web-"
  description = "tfai day2 web"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "app" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required"
  }

  user_data                   = <<-EOT
    #!/bin/bash
    dnf install -y httpd
    echo "<h1>Hello from Terraform + Claude</h1><p>$(hostname -f)</p>" > /var/www/html/index.html
    systemctl enable --now httpd
  EOT
  user_data_replace_on_change = true

  tags = {
    Name = "${var.name_prefix}-web"
  }
}

output "web_url" {
  value = "http://${aws_instance.app.public_ip}"
}

moved {
  from = aws_instance.web
  to   = aws_instance.app
}
