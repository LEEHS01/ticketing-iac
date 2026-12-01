# 계층 사이의 연결은 여기에서만 한다. 의존 방향은 network → platform → workload 한 방향이다.

module "network" {
  source = "./modules/network"

  namespace = local.namespace
}

module "platform" {
  source = "./modules/platform"

  namespace = local.namespace
  vpc_id    = module.network.vpc["main"].id

  lb_subnets           = [module.network.subnet["public-a"].id, module.network.subnet["public-b"].id]
  lb_listener_port     = local.infra.lb.listener_port
  lb_target_group_port = local.infra.lt.service_port

  data_subnets       = [module.network.subnet["private-a"].id, module.network.subnet["private-b"].id]
  data_allowed_cidrs = [module.network.subnet["private-a"].cidr_block, module.network.subnet["private-b"].cidr_block]

  db_instance_class = local.infra.db.instance_class
  cache_node_type   = local.infra.cache.node_type
}

module "workload" {
  source = "./modules/workload"

  namespace = local.namespace
  vpc_id    = module.network.vpc["main"].id

  asg_subnets = [module.network.subnet["private-a"].id, module.network.subnet["private-b"].id]
  lb_cidrs    = [module.network.subnet["public-a"].cidr_block, module.network.subnet["public-b"].cidr_block]

  target_group_arns     = [module.platform.target_group["web"].arn]
  instance_profile_name = module.platform.iamprofile["instance-web"].name

  service_port   = local.infra.lt.service_port
  image_tag      = local.infra.lt.image_tag
  instance_type  = local.infra.lt.instance_type
  deploy_version = local.infra.asg.deploy_version

  asg_min_size         = local.infra.asg.min_size
  asg_max_size         = local.infra.asg.max_size
  asg_desired_capacity = local.infra.asg.desired_capacity

  db    = module.platform.db["main"]
  cache = module.platform.cache["main"]
}
