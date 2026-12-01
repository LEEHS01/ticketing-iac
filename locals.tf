locals {
  org         = "tf-core"
  project     = "ticketing"
  environment = var.env

  namespace = "${local.project}-${local.environment}"

  infra = {
    lb = {
      listener_port = var.infra_lb_listener_port
    }

    lt = {
      service_port  = var.infra_lt_service_port
      image_tag     = var.infra_lt_image_tag
      instance_type = var.infra_lt_instance_type
    }

    asg = {
      deploy_version   = var.infra_asg_deploy_version
      min_size         = var.infra_asg_min_size
      max_size         = var.infra_asg_max_size
      desired_capacity = var.infra_asg_desired_capacity
    }

    db = {
      instance_class = var.infra_db_instance_class
    }

    cache = {
      node_type = var.infra_cache_node_type
    }
  }
}
