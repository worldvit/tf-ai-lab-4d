variable "instance_type" {
  description = "웹 서버 인스턴스 유형"
  type        = string
  default     = "t3.micro"
}

variable "name_prefix" {
  description = "리소스 이름 접두사"
  type        = string
  default     = "tfai-d2"
}
