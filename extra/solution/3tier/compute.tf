data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  servers = {
    web = {
      instance_type = "t3.micro"
      subnet_ids    = aws_subnet.web[*].id
      target_group  = aws_lb_target_group.web.arn
      user_data = templatefile("${path.module}/web.sh.tftpl", {
        resolver    = cidrhost(var.vpc_cidr, 2)
        app_alb_dns = aws_lb.app.dns_name
      })
    }
    app = {
      instance_type = "t3.small"
      subnet_ids    = aws_subnet.app[*].id
      target_group  = aws_lb_target_group.app.arn
      user_data = templatefile("${path.module}/app.sh.tftpl", {
        db_host      = aws_db_instance.main.address
        secret_arn   = aws_db_instance.main.master_user_secret[0].secret_arn
        jdbc_version = "3.5.11"
      })
    }
  }
}

resource "aws_launch_template" "server" {
  for_each               = local.servers
  name_prefix            = "${var.name}-${each.key}-"
  image_id               = data.aws_ssm_parameter.al2023.value
  instance_type          = each.value.instance_type
  vpc_security_group_ids = [aws_security_group.tier[each.key].id]
  user_data              = base64encode(each.value.user_data)

  iam_instance_profile {
    name = aws_iam_instance_profile.server[each.key].name
  }

  metadata_options {
    http_tokens = "required"
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name   = "${var.name}-${each.key}"
      Course = "04"
      Day    = "extra"
    }
  }
}

resource "aws_autoscaling_group" "server" {
  for_each                  = local.servers
  name                      = "${var.name}-${each.key}-asg"
  min_size                  = 2
  max_size                  = 4
  desired_capacity          = 2
  vpc_zone_identifier       = each.value.subnet_ids
  target_group_arns         = [each.value.target_group]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.server[each.key].id
    version = aws_launch_template.server[each.key].latest_version
  }

  instance_refresh {
    strategy = "Rolling"
  }

  tag {
    key                 = "Course"
    value               = "04"
    propagate_at_launch = true
  }

  # 서버가 부팅할 때 NAT와 시크릿 권한이 먼저 준비되어 있어야 한다
  depends_on = [
    aws_route_table_association.web,
    aws_route_table_association.app,
    aws_iam_role_policy.db_secret,
  ]
}
