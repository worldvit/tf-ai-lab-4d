# NAT 게이트웨이: 프라이빗 서브넷의 외부 나가기 전용 통로 (시간당 과금, 실습 후 즉시 삭제)
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "tfai-d2-nat-eip" }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = { Name = "tfai-d2-nat" }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}
