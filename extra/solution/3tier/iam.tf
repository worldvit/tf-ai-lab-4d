data "aws_iam_policy_document" "ec2" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "server" {
  for_each           = toset(["web", "app"])
  name               = "${var.name}-${each.key}-role"
  assume_role_policy = data.aws_iam_policy_document.ec2.json
}

# 콘솔의 세션 관리자로 서버에 접속하기 위한 권한
resource "aws_iam_role_policy_attachment" "ssm" {
  for_each   = aws_iam_role.server
  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# 앱 서버만 DB 암호를 읽는다
resource "aws_iam_role_policy" "db_secret" {
  name = "read-db-secret"
  role = aws_iam_role.server["app"].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "secretsmanager:GetSecretValue"
      Resource = aws_db_instance.main.master_user_secret[0].secret_arn
    }]
  })
}

resource "aws_iam_instance_profile" "server" {
  for_each = aws_iam_role.server
  name     = "${var.name}-${each.key}-profile"
  role     = each.value.name
}
