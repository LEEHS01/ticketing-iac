# ---------- 환경 ----------
variable "env" {
  type        = string
  description = "배포 환경 (dev, prod)"

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env는 dev 또는 prod 여야 한다."
  }
}

# ---------- 공통 값 (terraform.tfvars) ----------
variable "infra_lb_listener_port" {
  type        = number
  description = "ALB Listener 포트"
}

variable "infra_lt_service_port" {
  type        = number
  description = "애플리케이션 서비스 포트 (1024~65535)"

  validation {
    condition     = 1024 <= var.infra_lt_service_port && var.infra_lt_service_port <= 65535
    error_message = "infra_lt_service_port는 1024~65535 범위여야 한다."
  }
}

variable "infra_lt_image_tag" {
  type        = string
  description = "배포할 애플리케이션 이미지 태그"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+$", var.infra_lt_image_tag))
    error_message = "infra_lt_image_tag는 4.0 처럼 숫자.숫자 형식이어야 한다."
  }
}

variable "infra_asg_deploy_version" {
  type        = string
  description = "배포 버전. 바꾸면 ASG 인스턴스가 순차 교체된다"
}

# ---------- 환경마다 다른 값 (env.dev.tfvars, env.prod.tfvars) ----------
variable "infra_lt_instance_type" {
  type        = string
  description = "EC2 인스턴스 유형 (t3.micro, t3.small, t3.medium)"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.infra_lt_instance_type)
    error_message = "infra_lt_instance_type은 t3.micro, t3.small, t3.medium 중 하나여야 한다."
  }
}

variable "infra_asg_min_size" {
  type        = number
  description = "ASG 최소 인스턴스 수"
}

variable "infra_asg_max_size" {
  type        = number
  description = "ASG 최대 인스턴스 수"
}

variable "infra_asg_desired_capacity" {
  type        = number
  description = "ASG 희망 인스턴스 수"
}

variable "infra_db_instance_class" {
  type        = string
  description = "RDS 인스턴스 클래스"
}

variable "infra_cache_node_type" {
  type        = string
  description = "ElastiCache 노드 유형"
}
