variable "namespace" {
  type        = string
  description = "리소스 이름 접두어"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID (network 출력)"
}

variable "asg_subnets" {
  type        = list(string)
  description = "ASG 인스턴스를 배치할 private 서브넷 ID 목록 (network 출력)"
}

variable "lb_cidrs" {
  type        = list(string)
  description = "서비스 포트 접근을 허용할 CIDR 목록 (ALB가 있는 public 서브넷 CIDR)"
}

variable "target_group_arns" {
  type        = list(string)
  description = "ASG 인스턴스를 등록할 Target Group ARN 목록 (platform 출력)"
}

variable "instance_profile_name" {
  type        = string
  description = "EC2 인스턴스 프로파일 이름 (platform 출력)"
}

variable "service_port" {
  type        = number
  description = "애플리케이션 서비스 포트"
}

variable "image_tag" {
  type        = string
  description = "배포할 애플리케이션 이미지 태그"
}

variable "deploy_version" {
  type        = string
  description = "배포 버전. 바꾸면 ASG 인스턴스가 순차 교체된다"
}

variable "db" {
  type = object({
    address    = string
    port       = number
    name       = string
    username   = string
    secret_arn = string
  })
  description = "MySQL 접속 정보 (platform 출력). 비밀번호는 secret_arn 의 Secrets Manager 에서 읽는다"
}

variable "cache" {
  type = object({
    address = string
    port    = number
  })
  description = "Redis 접속 정보 (platform 출력)"
}

variable "instance_type" {
  type        = string
  description = "EC2 인스턴스 유형 (환경마다 다른 값)"
}

variable "asg_min_size" {
  type        = number
  description = "ASG 최소 인스턴스 수 (환경마다 다른 값)"
}

variable "asg_max_size" {
  type        = number
  description = "ASG 최대 인스턴스 수 (환경마다 다른 값)"
}

variable "asg_desired_capacity" {
  type        = number
  description = "ASG 희망 인스턴스 수 (환경마다 다른 값)"
}
