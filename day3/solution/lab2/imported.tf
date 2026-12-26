import {
  to = aws_cloudwatch_log_group.imported
  id = "/tfai/d3/imported"
}

resource "aws_cloudwatch_log_group" "imported" {
  name              = "/tfai/d3/imported"
  retention_in_days = 1
}
