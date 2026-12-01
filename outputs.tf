output "environment" {
  value = local.environment
}

output "endpoint" {
  value = "http://${module.platform.lb["web"].dns_name}:${local.infra.lb.listener_port}"
}

output "asg" {
  value = module.workload.asg
}

output "db" {
  value = {
    address = module.platform.db["main"].address
    port    = module.platform.db["main"].port
  }
}
