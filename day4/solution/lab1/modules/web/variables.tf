variable "name_prefix" {
  description = "리소스 이름 접두사"
  type        = string
}

variable "vpc_id" {
  description = "웹 서버를 배치할 VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "ALB를 배치할 퍼블릭 서브넷"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "웹 서버를 배치할 프라이빗 서브넷"
  type        = list(string)
}

variable "instance_type" {
  description = "웹 서버 인스턴스 유형"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "웹 서버 최소 대수(원하는 대수와 같게 시작)"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "웹 서버 최대 대수"
  type        = number
  default     = 4
}

variable "extra_tags" {
  description = "인스턴스에 전파할 추가 태그"
  type        = map(string)
  default     = {}
}
