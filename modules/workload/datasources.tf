data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

data "aws_region" "current" {}

# Launch Template 의 tag_specifications 에는 default_tags 가 적용되지 않아서 직접 읽어 붙인다
data "aws_default_tags" "this" {}
