resource "aws_elasticache_subnet_group" "this" {
  name       = "${local.namespace}-cachesubnet-${local.cache.name}"
  subnet_ids = local.cache.subnets

  tags = {
    Name = "${local.namespace}-cachesubnet-${local.cache.name}"
  }
}

resource "aws_security_group" "cache" {
  name        = "${local.namespace}-sg-cache-${local.cache.name}"
  description = "${local.namespace} ElastiCache Redis"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = local.cache.port
    to_port     = local.cache.port
    protocol    = "tcp"
    cidr_blocks = local.cache.allowed_cidrs
  }

  tags = {
    Name = "${local.namespace}-sg-cache-${local.cache.name}"
  }
}

# 대기열, 좌석 선점, 요청 제한을 여러 인스턴스가 함께 쓴다. Lua 스크립트 때문에 클러스터 모드는 쓰지 않는다
resource "aws_elasticache_cluster" "this" {
  cluster_id = "${local.namespace}-cache-${local.cache.name}"

  engine          = local.cache.engine
  engine_version  = local.cache.engine_version
  node_type       = local.cache.node_type
  num_cache_nodes = local.cache.num_cache_nodes
  port            = local.cache.port

  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = [aws_security_group.cache.id]

  apply_immediately = local.cache.apply_immediately

  tags = {
    Name = "${local.namespace}-cache-${local.cache.name}"
  }
}
