# 서비스 포트는 ALB 가 있는 public 서브넷에서만 받는다. SSH(22)는 열지 않는다
resource "aws_security_group" "this" {
  name        = "${local.namespace}-sg-instance-${local.lt.name}"
  description = "${local.namespace} ${local.lt.name} instance"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = local.lt.service_port
    to_port     = local.lt.service_port
    protocol    = "tcp"
    cidr_blocks = local.lt.ingress_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-instance-${local.lt.name}"
  }
}

resource "aws_launch_template" "this" {
  name          = "${local.namespace}-lt-${local.lt.name}"
  image_id      = local.lt.ami
  instance_type = local.lt.instance_type
  user_data     = local.lt.user_data_base64

  vpc_security_group_ids = [aws_security_group.this.id]
  update_default_version = true

  iam_instance_profile {
    name = local.lt.instance_profile_name
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = local.lt.http_tokens
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(local.default_tags, {
      Name = "${local.namespace}-instance-${local.lt.name}"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(local.default_tags, {
      Name = "${local.namespace}-volume-${local.lt.name}"
    })
  }

  tags = {
    Name = "${local.namespace}-lt-${local.lt.name}"
  }
}

resource "aws_autoscaling_group" "this" {
  name = "${local.namespace}-asg-${local.asg.name}"

  min_size         = local.asg.min_size
  max_size         = local.asg.max_size
  desired_capacity = local.asg.desired_capacity

  vpc_zone_identifier = local.asg.subnets
  target_group_arns   = local.asg.target_group_arns

  health_check_type         = local.asg.health_check_type
  health_check_grace_period = local.asg.health_check_grace_period

  launch_template {
    id      = aws_launch_template.this.id
    version = aws_launch_template.this.latest_version
  }

  # Launch Template 이 바뀌거나 DeployVersion 태그가 바뀌면 인스턴스를 순차 교체한다
  instance_refresh {
    strategy = "Rolling"
    triggers = ["tag"]

    preferences {
      min_healthy_percentage = local.asg.min_healthy_percentage
    }
  }

  tag {
    key                 = "Name"
    value               = "${local.namespace}-asg-${local.asg.name}"
    propagate_at_launch = false
  }

  tag {
    key                 = "DeployVersion"
    value               = local.asg.deploy_version
    propagate_at_launch = true
  }

  # ASG 의 tag 블록에는 default_tags 가 적용되지 않아서 하나씩 적는다
  tag {
    key                 = "Organization"
    value               = local.default_tags["Organization"]
    propagate_at_launch = false
  }

  tag {
    key                 = "Project"
    value               = local.default_tags["Project"]
    propagate_at_launch = false
  }

  tag {
    key                 = "ManagedBy"
    value               = local.default_tags["ManagedBy"]
    propagate_at_launch = false
  }

  tag {
    key                 = "Environment"
    value               = local.default_tags["Environment"]
    propagate_at_launch = false
  }
}
