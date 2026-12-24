# S3 버킷 1개: 이름 충돌 방지 접두사, 퍼블릭 액세스 전체 차단
resource "aws_s3_bucket" "lab" {
  bucket_prefix = "tfai-d1-"
  force_destroy = true # 실습용: 객체가 있어도 destroy 허용
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_name" {
  value = aws_s3_bucket.lab.bucket
}
