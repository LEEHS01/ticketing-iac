resource "aws_db_subnet_group" "this" {
  name       = "${var.namespace}-dbsubnet-${local.db.name}"
  subnet_ids = var.data_subnets

  tags = {
    Name = "${var.namespace}-dbsubnet-${local.db.name}"
  }
}

# workload 의 Security Group 을 참조하면 의존 방향이 거꾸로 되므로 private 서브넷 CIDR 로 허용한다
resource "aws_security_group" "db" {
  name        = "${var.namespace}-sg-db-${local.db.name}"
  description = "${var.namespace} RDS MySQL"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = local.db.port
    to_port     = local.db.port
    protocol    = "tcp"
    cidr_blocks = var.data_allowed_cidrs
  }

  tags = {
    Name = "${var.namespace}-sg-db-${local.db.name}"
  }
}

resource "aws_db_instance" "this" {
  identifier = "${var.namespace}-db-${local.db.name}"

  engine            = local.db.engine
  engine_version    = local.db.engine_version
  instance_class    = local.db.instance_class
  allocated_storage = local.db.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = local.db.db_name
  username = local.db.username
  port     = local.db.port

  # 비밀번호를 코드와 변수에 두지 않는다. RDS 가 만들어 Secrets Manager 에 보관한다
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = false

  # 실습용 설정: 백업과 최종 스냅샷 없이 바로 지울 수 있게 한다
  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false
  apply_immediately       = true

  tags = {
    Name = "${var.namespace}-db-${local.db.name}"
  }
}
