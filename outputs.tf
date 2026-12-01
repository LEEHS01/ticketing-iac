output "instance" {
  value = {
    (local.instance.name) = {
      id        = aws_instance.this.id
      public_ip = aws_instance.this.public_ip
    }
  }
}

output "sg" {
  value = {
    (local.instance.name) = {
      id   = aws_security_group.this.id
      name = aws_security_group.this.name
    }
  }
}

output "web_endpoint" {
  value = "http://${aws_instance.this.public_ip}:${local.instance.allow_access.port}"
}
