# 계층별 보안 그룹: alb -> web -> ialb -> app -> db 순서로만 허용
resource "aws_security_group" "tier" {
  for_each    = toset(["alb", "web", "ialb", "app", "db"])
  name_prefix = "${var.name}-${each.key}-"
  description = "${var.name} ${each.key}"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "${var.name}-${each.key}" }
}

resource "aws_vpc_security_group_ingress_rule" "internet" {
  for_each          = toset(["80", "443"])
  security_group_id = aws_security_group.tier["alb"].id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = tonumber(each.key)
  to_port           = tonumber(each.key)
  ip_protocol       = "tcp"
}

locals {
  chain = {
    web  = { from = "alb", port = 80 }
    ialb = { from = "web", port = 80 }
    app  = { from = "ialb", port = 8080 }
    db   = { from = "app", port = 3306 }
  }
}

resource "aws_vpc_security_group_ingress_rule" "chain" {
  for_each                     = local.chain
  security_group_id            = aws_security_group.tier[each.key].id
  referenced_security_group_id = aws_security_group.tier[each.value.from].id
  from_port                    = each.value.port
  to_port                      = each.value.port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "all" {
  for_each          = toset(["alb", "web", "ialb", "app"])
  security_group_id = aws_security_group.tier[each.key].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
