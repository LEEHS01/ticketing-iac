# dev 환경 값. -var-file 로 지정한다
env = "dev"

infra_lt_instance_type     = "t3.micro"
infra_asg_min_size         = 1
infra_asg_max_size         = 2
infra_asg_desired_capacity = 1

infra_db_instance_class = "db.t4g.micro"
infra_cache_node_type   = "cache.t4g.micro"
