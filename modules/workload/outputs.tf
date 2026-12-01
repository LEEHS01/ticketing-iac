output "asg" {
  value = {
    (local.asg.name) = {
      name = aws_autoscaling_group.this.name
      arn  = aws_autoscaling_group.this.arn
    }
  }
}

output "sg" {
  value = {
    (local.lt.name) = {
      id = aws_security_group.this.id
    }
  }
}
