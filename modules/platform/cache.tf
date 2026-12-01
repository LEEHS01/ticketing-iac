resource "aws_elasticache_subnet_group" "this" {
  name       = "${var.namespace}-cachesubnet-${local.cache.name}"
  subnet_ids = var.data_subnets

  tags = {
    Name = "${var.namespace}-cachesubnet-${local.cache.name}"
  }
}

resource "aws_security_group" "cache" {
  name        = "${var.namespace}-sg-cache-${local.cache.name}"
  description = "${var.namespace} ElastiCache Redis"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = local.cache.port
    to_port     = local.cache.port
    protocol    = "tcp"
    cidr_blocks = var.data_allowed_cidrs
  }

  tags = {
    Name = "${var.namespace}-sg-cache-${local.cache.name}"
  }
}

# 세션, 대기열, 좌석 선점을 여러 인스턴스가 함께 쓴다. Lua 스크립트 때문에 클러스터 모드는 쓰지 않는다
resource "aws_elasticache_cluster" "this" {
  cluster_id = "${var.namespace}-cache-${local.cache.name}"

  engine          = "redis"
  engine_version  = local.cache.engine_version
  node_type       = local.cache.node_type
  num_cache_nodes = 1
  port            = local.cache.port

  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = [aws_security_group.cache.id]

  apply_immediately = true

  tags = {
    Name = "${var.namespace}-cache-${local.cache.name}"
  }
}
