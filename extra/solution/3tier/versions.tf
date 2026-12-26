terraform {
  required_version = "~> 1.17"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-2"
  default_tags {
    tags = {
      Course = "04"
      Day    = "extra"
    }
  }
}

# 도메인 관리 계정의 Route 53만 다루는 두 번째 provider
provider "aws" {
  alias  = "dns"
  region = "ap-northeast-2"
  assume_role {
    role_arn = var.dns_role_arn
  }
}
