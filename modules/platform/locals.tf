# 변수와 data 로 받은 값, 리소스 설정 값을 여기에 모은다. 리소스는 local 만 참조한다.
locals {
  namespace = var.namespace
  vpc_id    = var.vpc_id

  lb = {
    name = "web"

    subnets  = var.lb_subnets
    internal = false

    listener_port = var.lb_listener_port
    protocol      = "HTTP"

    # 누구나 접속하는 서비스라 전체를 허용한다
    ingress_cidrs = ["0.0.0.0/0"]

    target_group_port    = var.lb_target_group_port
    deregistration_delay = 30

    # nginx → backend → MySQL 까지 거치는 경로로 확인한다
    health_check = {
      path                = "/api/shows"
      matcher             = "200"
      interval            = 15
      timeout             = 5
      healthy_threshold   = 2
      unhealthy_threshold = 3
    }
  }

  iamrole = {
    name = "instance-web"

    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role_policy.json
    policy_arn         = data.aws_iam_policy.ssm_core.arn
  }

  # RDS 가 만들어진 뒤에야 정해지는 값이라 iamrole 과 따로 둔다.
  # 같이 묶으면 IAM Role 까지 RDS 생성을 기다리게 된다
  iam_role_policy = {
    name   = "read-db-secret"
    policy = data.aws_iam_policy_document.read_db_secret.json
  }

  db = {
    name = "main"

    subnets       = var.data_subnets
    allowed_cidrs = var.data_allowed_cidrs

    engine            = "mysql"
    engine_version    = "8.4"
    instance_class    = var.db_instance_class
    allocated_storage = 20
    storage_type      = "gp3"
    storage_encrypted = true
    port              = 3306
    db_name           = "ticketing"
    username          = "ticketing"

    publicly_accessible = false
    multi_az            = false

    # 실습용 설정: 백업과 최종 스냅샷 없이 바로 지울 수 있게 한다
    backup_retention_period = 0
    skip_final_snapshot     = true
    deletion_protection     = false
    apply_immediately       = true
  }

  cache = {
    name = "main"

    subnets       = var.data_subnets
    allowed_cidrs = var.data_allowed_cidrs

    engine            = "redis"
    engine_version    = "7.1"
    node_type         = var.cache_node_type
    num_cache_nodes   = 1
    port              = 6379
    apply_immediately = true
  }
}
