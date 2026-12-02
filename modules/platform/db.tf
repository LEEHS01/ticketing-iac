resource "aws_db_subnet_group" "this" {
  name       = "${local.namespace}-dbsubnet-${local.db.name}"
  subnet_ids = local.db.subnets

  tags = {
    Name = "${local.namespace}-dbsubnet-${local.db.name}"
  }
}

# workload 의 Security Group 을 참조하면 의존 방향이 거꾸로 되므로 private 서브넷 CIDR 로 허용한다
resource "aws_security_group" "db" {
  name        = "${local.namespace}-sg-db-${local.db.name}"
  description = "${local.namespace} RDS MySQL"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = local.db.port
    to_port     = local.db.port
    protocol    = "tcp"
    cidr_blocks = local.db.allowed_cidrs
  }

  tags = {
    Name = "${local.namespace}-sg-db-${local.db.name}"
  }
}

resource "aws_db_instance" "this" {
  identifier = "${local.namespace}-db-${local.db.name}"

  engine            = local.db.engine
  engine_version    = local.db.engine_version
  instance_class    = local.db.instance_class
  allocated_storage = local.db.allocated_storage
  storage_type      = local.db.storage_type
  storage_encrypted = local.db.storage_encrypted

  db_name  = local.db.db_name
  username = local.db.username
  port     = local.db.port

  # 비밀번호를 코드와 변수에 두지 않는다. RDS 가 만들어 Secrets Manager 에 보관한다
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = local.db.publicly_accessible
  multi_az               = local.db.multi_az

  backup_retention_period = local.db.backup_retention_period
  skip_final_snapshot     = local.db.skip_final_snapshot
  deletion_protection     = local.db.deletion_protection
  apply_immediately       = local.db.apply_immediately

  tags = {
    Name = "${local.namespace}-db-${local.db.name}"
  }
}
