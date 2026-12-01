# ticketing-iac

미리내 마당(티켓 예매 서비스)의 AWS 인프라를 Terraform 코드로 만든다.
코드 1벌로 dev 와 prod 를 각각 독립된 State 로 생성한다.

## 구성

```
사용자 → ALB(public 서브넷 2개) → ASG 인스턴스(private 서브넷 2개) → RDS MySQL, ElastiCache Redis
                                    └ NAT 게이트웨이로 이미지 다운로드, 접속은 SSM
```

| 계층 | 디렉터리 | 리소스 |
|---|---|---|
| network | modules/network | VPC, 인터넷 게이트웨이, public/private 서브넷 2개씩, 라우팅 테이블, NAT 게이트웨이 |
| platform | modules/platform | ALB, Target Group, Listener, EC2용 IAM Role과 인스턴스 프로파일, RDS MySQL, ElastiCache Redis |
| workload | modules/workload | Launch Template, Auto Scaling Group, 인스턴스용 Security Group, user_data |

계층 사이의 연결은 root 의 main.tf 에서만 한다. 의존 방향은 network → platform → workload 이다.

## 사전 조건

- Terraform 1.17.0 이상, AWS CLI v2, tflint
- AWS 자격 증명 (`aws sts get-caller-identity` 로 확인)
- State 를 저장할 S3 버킷. providers.tf 의 `bucket` 값을 자신의 버킷 이름으로 맞춘다
- 비밀 값은 Terraform 에 넘기지 않는다. DB 비밀번호는 RDS 가 만들어 Secrets Manager 에 보관하고, 인스턴스가 IAM Role 로 읽는다

## 실행 방법

dev 환경

```
terraform init -backend-config="env.dev.backend.hcl"
terraform plan  -input=false -var-file="env.dev.tfvars"
terraform apply -input=false -var-file="env.dev.tfvars"
terraform output endpoint
```

prod 환경 (환경을 바꿀 때는 -reconfigure 를 붙인다)

```
terraform init -backend-config="env.prod.backend.hcl" -reconfigure
terraform apply -input=false -var-file="env.prod.tfvars"
terraform output endpoint
```

apply 가 끝난 뒤 인스턴스가 이미지를 받고 서비스가 응답하기까지 몇 분 걸린다.
`terraform output endpoint` 의 주소로 접속해 공연 목록이 보이면 정상이다.

apply 전에 지금 어느 환경의 backend 인지 확인한다.

```
terraform output environment
```

## 배포 버전 변경

terraform.tfvars 의 `infra_asg_deploy_version` 값을 바꾸고 apply 하면 ASG 인스턴스가 한 대씩 교체된다.

## 정리 방법

환경마다 backend 를 바꿔서 destroy 한다.

```
terraform init -backend-config="env.dev.backend.hcl" -reconfigure
terraform destroy -input=false -var-file="env.dev.tfvars"

terraform init -backend-config="env.prod.backend.hcl" -reconfigure
terraform destroy -input=false -var-file="env.prod.tfvars"
```

정리 후 확인

```
terraform state list
aws resourcegroupstaggingapi get-resources --region ap-northeast-2 --tag-filters Key=Project,Values=ticketing --query 'ResourceTagMappingList[].ResourceARN'
```

State 버킷은 destroy 대상이 아니다.

## 코드 검증

```
terraform fmt -check -recursive
terraform validate
tflint --init
tflint --recursive
```
