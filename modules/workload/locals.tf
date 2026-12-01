locals {
  lt = {
    name = "web"

    ami           = data.aws_ami.amazon_linux.id
    instance_type = var.instance_type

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

    min_size         = var.asg_min_size
    max_size         = var.asg_max_size
    desired_capacity = var.asg_desired_capacity

    health_check_grace_period = 420
  }
}
