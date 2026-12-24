data "aws_ec2_managed_prefix_list" "s3" {
  name = "com.amazonaws.ap-northeast-2.s3"
}

# ALB용 보안 그룹: 인터넷에서 80번만 허용
resource "aws_security_group" "alb" {
  name_prefix = "${var.name_prefix}-alb-"
  description = "alb"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  description       = "Public HTTP to ALB"
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

# ALB는 웹 서버 보안 그룹의 80번으로만 나간다
resource "aws_vpc_security_group_egress_rule" "alb_to_web" {
  description                  = "ALB to web servers"
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.web.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# 웹 서버용 보안 그룹: ALB 보안 그룹에서 오는 80번만 허용
resource "aws_security_group" "web" {
  name_prefix = "${var.name_prefix}-web-"
  description = "web"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "web_from_alb" {
  description                  = "HTTP from ALB only"
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# 웹 서버는 S3 엔드포인트(패키지 저장소)의 443으로만 나간다
resource "aws_vpc_security_group_egress_rule" "web_to_s3" {
  description       = "HTTPS to S3 prefix list for package repository"
  security_group_id = aws_security_group.web.id
  prefix_list_id    = data.aws_ec2_managed_prefix_list.s3.id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
