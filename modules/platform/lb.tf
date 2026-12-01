resource "aws_security_group" "lb" {
  name        = "${var.namespace}-sg-alb-${local.lb.name}"
  description = "${var.namespace} ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = var.lb_listener_port
    to_port     = var.lb_listener_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.namespace}-sg-alb-${local.lb.name}"
  }
}

resource "aws_lb" "this" {
  name               = "${var.namespace}-alb-${local.lb.name}"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.lb_subnets
  security_groups    = [aws_security_group.lb.id]

  tags = {
    Name = "${var.namespace}-alb-${local.lb.name}"
  }
}

resource "aws_lb_target_group" "this" {
  name        = "${var.namespace}-tg-${local.lb.name}"
  port        = var.lb_target_group_port
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = var.vpc_id

  deregistration_delay = 30

  health_check {
    path                = local.lb.health_check.path
    matcher             = local.lb.health_check.matcher
    interval            = local.lb.health_check.interval
    timeout             = local.lb.health_check.timeout
    healthy_threshold   = local.lb.health_check.healthy_threshold
    unhealthy_threshold = local.lb.health_check.unhealthy_threshold
  }

  tags = {
    Name = "${var.namespace}-tg-${local.lb.name}"
  }
}

resource "aws_lb_listener" "this" {
  load_balancer_arn = aws_lb.this.arn
  port              = var.lb_listener_port
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }

  tags = {
    Name = "${var.namespace}-listener-${local.lb.name}"
  }
}
