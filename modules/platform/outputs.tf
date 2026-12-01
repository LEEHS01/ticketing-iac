output "lb" {
  value = {
    (local.lb.name) = {
      arn               = aws_lb.this.arn
      dns_name          = aws_lb.this.dns_name
      security_group_id = aws_security_group.lb.id
    }
  }
}

output "target_group" {
  value = {
    (local.lb.name) = {
      arn = aws_lb_target_group.this.arn
    }
  }

  # Listener 에 연결된 뒤에 넘겨야 ASG 가 Target Group 에 등록할 수 있다
  depends_on = [aws_lb_listener.this]
}

output "iamprofile" {
  value = {
    (local.iamrole.name) = {
      name = aws_iam_instance_profile.this.name
      arn  = aws_iam_instance_profile.this.arn
    }
  }

  # 정책이 붙은 뒤에 인스턴스가 만들어지게 한다
  depends_on = [
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy.read_db_secret,
  ]
}

output "db" {
  value = {
    (local.db.name) = {
      address    = aws_db_instance.this.address
      port       = aws_db_instance.this.port
      name       = aws_db_instance.this.db_name
      username   = aws_db_instance.this.username
      secret_arn = aws_db_instance.this.master_user_secret[0].secret_arn
    }
  }
}

output "cache" {
  value = {
    (local.cache.name) = {
      address = aws_elasticache_cluster.this.cache_nodes[0].address
      port    = aws_elasticache_cluster.this.port
    }
  }
}
