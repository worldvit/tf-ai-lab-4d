variable "sg_names" {
  description = "보안 그룹 용도 목록"
  type        = list(string)
  default     = ["web", "app", "db"]
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "count" {
  count       = length(var.sg_names)
  name        = "tfai-d2-count-${var.sg_names[count.index]}"
  description = "count demo"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_security_group" "each" {
  for_each    = toset(var.sg_names)
  name        = "tfai-d2-each-${each.key}"
  description = "for_each demo"
  vpc_id      = data.aws_vpc.default.id
}
