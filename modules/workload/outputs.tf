output "asg" {
  value = {
    (local.asg.name) = {
      name = aws_autoscaling_group.this.name
      arn  = aws_autoscaling_group.this.arn
    }
  }
}
