variable "instance_type" {
  type        = string
  default     = "t3.small"
  description = "EC2 인스턴스 유형 (t3.micro, t3.small, t3.medium)"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "instance_type은 t3.micro, t3.small, t3.medium 중 하나여야 한다."
  }
}

variable "service_port" {
  type        = number
  default     = 8080
  description = "애플리케이션 서비스 포트 (1024~65535)"

  validation {
    condition     = 1024 <= var.service_port && var.service_port <= 65535
    error_message = "service_port는 1024~65535 범위여야 한다."
  }
}

variable "cidr_blocks" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "서비스 포트 접근을 허용할 CIDR 목록"

  validation {
    condition     = length(var.cidr_blocks) > 0
    error_message = "cidr_blocks는 최소 1개 이상의 CIDR을 포함해야 한다."
  }
}

variable "app_image_tag" {
  type        = string
  default     = "4.0"
  description = "배포할 애플리케이션 이미지 태그 (harpda/ticketing-backend, harpda/ticketing-frontend)"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+$", var.app_image_tag))
    error_message = "app_image_tag는 4.0 처럼 숫자.숫자 형식이어야 한다."
  }
}
