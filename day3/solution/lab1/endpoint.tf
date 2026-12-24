# S3 게이트웨이 엔드포인트: 프라이빗 서브넷에서 인터넷 없이 S3에 접근
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.ap-northeast-2.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]

  tags = { Name = "tfai-d3-s3-endpoint" }
}
