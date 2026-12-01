locals {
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
