# prod 환경 값. -var-file 로 지정한다
env = "prod"

infra_lt_instance_type     = "t3.small"
infra_asg_min_size         = 2
infra_asg_max_size         = 4
infra_asg_desired_capacity = 2

infra_db_instance_class = "db.t4g.small"
infra_cache_node_type   = "cache.t4g.small"
