output "vpc" {
  value = {
    (local.vpc.name) = {
      id         = aws_vpc.this.id
      cidr_block = aws_vpc.this.cidr_block
    }
  }
}

output "subnet" {
  value = {
    (local.subnet.public_0.name) = {
      id                = aws_subnet.public_0.id
      cidr_block        = aws_subnet.public_0.cidr_block
      availability_zone = aws_subnet.public_0.availability_zone
    }

    (local.subnet.public_1.name) = {
      id                = aws_subnet.public_1.id
      cidr_block        = aws_subnet.public_1.cidr_block
      availability_zone = aws_subnet.public_1.availability_zone
    }

    (local.subnet.private_0.name) = {
      id                = aws_subnet.private_0.id
      cidr_block        = aws_subnet.private_0.cidr_block
      availability_zone = aws_subnet.private_0.availability_zone
    }

    (local.subnet.private_1.name) = {
      id                = aws_subnet.private_1.id
      cidr_block        = aws_subnet.private_1.cidr_block
      availability_zone = aws_subnet.private_1.availability_zone
    }
  }

  # 라우팅까지 준비된 뒤에 서브넷을 넘긴다.
  # 그래야 private 서브넷의 인스턴스가 뜨자마자 NAT 로 이미지를 받을 수 있다.
  depends_on = [
    aws_route.public_internet,
    aws_route.private_nat,
    aws_route_table_association.public_0,
    aws_route_table_association.public_1,
    aws_route_table_association.private_0,
    aws_route_table_association.private_1,
  ]
}
