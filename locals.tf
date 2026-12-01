locals {
  org     = "tf-core"
  project = "ticketing"

  namespace = local.project

  vpc_id = data.aws_vpc.default.id

  instance = {
    name = "web"

    ami                         = data.aws_ami.amazon_linux.id
    instance_type               = var.instance_type
    subnet_id                   = data.aws_subnets.default.ids[0]
    associate_public_ip_address = true
    volume_size                 = 16

    allow_access = {
      port        = var.service_port
      cidr_blocks = var.cidr_blocks
    }
  }

  iamrole = {
    name = "instance-web"

    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role_policy.json
    policy_arn         = data.aws_iam_policy.ssm_core.arn
  }
}
