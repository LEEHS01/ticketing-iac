resource "aws_security_group" "lb" {
  name        = "${local.namespace}-sg-alb-${local.lb.name}"
  description = "${local.namespace} ALB"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = local.lb.listener_port
    to_port     = local.lb.listener_port
    protocol    = "tcp"
    cidr_blocks = local.lb.ingress_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.namespace}-sg-alb-${local.lb.name}"
  }
}

resource "aws_lb" "this" {
  name               = "${local.namespace}-alb-${local.lb.name}"
  load_balancer_type = "application"
  internal           = local.lb.internal
  subnets            = local.lb.subnets
  security_groups    = [aws_security_group.lb.id]

  tags = {
    Name = "${local.namespace}-alb-${local.lb.name}"
  }
}

resource "aws_lb_target_group" "this" {
  name        = "${local.namespace}-tg-${local.lb.name}"
  port        = local.lb.target_group_port
  protocol    = local.lb.protocol
  target_type = "instance"
  vpc_id      = local.vpc_id

  deregistration_delay = local.lb.deregistration_delay

  health_check {
    path                = local.lb.health_check.path
    matcher             = local.lb.health_check.matcher
    interval            = local.lb.health_check.interval
    timeout             = local.lb.health_check.timeout
    healthy_threshold   = local.lb.health_check.healthy_threshold
    unhealthy_threshold = local.lb.health_check.unhealthy_threshold
  }

  tags = {
    Name = "${local.namespace}-tg-${local.lb.name}"
  }
}

resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  port              = local.lb.listener_port
  protocol          = local.lb.protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }

  tags = {
    Name = "${local.namespace}-listener-${local.lb.name}"
  }
}
