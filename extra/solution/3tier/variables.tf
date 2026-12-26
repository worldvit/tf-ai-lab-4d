variable "dns_role_arn" {
  type        = string
  description = "도메인 관리 계정의 tf-lab-dns 역할 ARN"
}

variable "zone_name" {
  type    = string
  default = "adfontes.cloud"
}

variable "domain_name" {
  type    = string
  default = "tf.adfontes.cloud"
}

variable "name" {
  type    = string
  default = "tfai-ex"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
