# 변수로 받은 값과 리소스 설정 값을 여기에 모은다. 리소스는 local 만 참조한다.
locals {
  namespace = var.namespace

  vpc = {
    name       = "main"
    cidr_block = "10.0.0.0/16"
  }

  subnet = {
    public_0 = {
      name              = "public-a"
      cidr_block        = "10.0.0.0/24"
      availability_zone = "ap-northeast-2a"
    }

    public_1 = {
      name              = "public-b"
      cidr_block        = "10.0.1.0/24"
      availability_zone = "ap-northeast-2b"
    }

    private_0 = {
      name              = "private-a"
      cidr_block        = "10.0.10.0/24"
      availability_zone = "ap-northeast-2a"
    }

    private_1 = {
      name              = "private-b"
      cidr_block        = "10.0.11.0/24"
      availability_zone = "ap-northeast-2b"
    }
  }
}
