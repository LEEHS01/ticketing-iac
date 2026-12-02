# 변수와 data 로 받은 값, 리소스 설정 값을 여기에 모은다. 리소스는 local 만 참조한다.
locals {
  namespace = var.namespace
  vpc_id    = var.vpc_id

  # Launch Template 과 ASG 의 태그에는 default_tags 가 적용되지 않아서 직접 붙인다
  default_tags = data.aws_default_tags.this.tags

  lt = {
    name = "web"

    ami                   = data.aws_ami.amazon_linux.id
    instance_type         = var.instance_type
    instance_profile_name = var.instance_profile_name

    service_port  = var.service_port
    ingress_cidrs = var.lb_cidrs

    # IMDSv2 만 허용한다
    http_tokens = "required"

    user_data_base64 = base64encode(templatefile("${path.module}/templates/user_data.sh.tpl", {
      region        = data.aws_region.current.region
      service_port  = var.service_port
      image_tag     = var.image_tag
      db_host       = var.db.address
      db_port       = var.db.port
      db_name       = var.db.name
      db_user       = var.db.username
      db_secret_arn = var.db.secret_arn
      redis_host    = var.cache.address
      redis_port    = var.cache.port
    }))
  }

  asg = {
    name = "web"

    subnets           = var.asg_subnets
    target_group_arns = var.target_group_arns
    deploy_version    = var.deploy_version

    min_size         = var.asg_min_size
    max_size         = var.asg_max_size
    desired_capacity = var.asg_desired_capacity

    health_check_type         = "ELB"
    health_check_grace_period = 420

    # 순차 교체 중에도 절반은 서비스하게 한다
    min_healthy_percentage = 50
  }
}
