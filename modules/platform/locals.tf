locals {
  lb = {
    name = "web"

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

  db = {
    name = "main"

    engine            = "mysql"
    engine_version    = "8.4"
    instance_class    = var.db_instance_class
    allocated_storage = 20
    port              = 3306
    db_name           = "ticketing"
    username          = "ticketing"
  }

  cache = {
    name = "main"

    engine_version = "7.1"
    node_type      = var.cache_node_type
    port           = 6379
  }
}
