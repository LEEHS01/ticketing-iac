variable "namespace" {
  type        = string
  description = "리소스 이름 접두어"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID (network 출력)"
}

variable "lb_subnets" {
  type        = list(string)
  description = "ALB를 배치할 public 서브넷 ID 목록 (network 출력)"
}

variable "lb_listener_port" {
  type        = number
  description = "ALB Listener 포트"
}

variable "lb_target_group_port" {
  type        = number
  description = "Target Group 포트 (인스턴스의 서비스 포트)"
}

variable "data_subnets" {
  type        = list(string)
  description = "RDS, ElastiCache를 배치할 private 서브넷 ID 목록 (network 출력)"
}

variable "data_allowed_cidrs" {
  type        = list(string)
  description = "RDS, ElastiCache 접근을 허용할 CIDR 목록 (private 서브넷 CIDR)"
}

variable "db_instance_class" {
  type        = string
  description = "RDS 인스턴스 클래스 (환경마다 다른 값)"
}

variable "cache_node_type" {
  type        = string
  description = "ElastiCache 노드 유형 (환경마다 다른 값)"
}
