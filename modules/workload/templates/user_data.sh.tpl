#!/bin/bash
# 미리내 마당(티켓 예매) 자동 배포. 인스턴스에는 backend, frontend 컨테이너만 실행한다.
# MySQL 은 RDS, Redis 는 ElastiCache 를 쓰므로 인스턴스가 몇 대여도 같은 데이터를 본다.
# Terraform templatefile() 이 채우는 값: region, service_port, image_tag, db_*, redis_*
# 셸 변수는 $${...} 로 적어야 Terraform 이 해석하지 않는다.
set -euo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1

dnf install -y docker
systemctl enable --now docker

install -d -m 700 /opt/ticketing

cat > /opt/ticketing/start.sh <<'SCRIPT'
#!/bin/bash
set -euo pipefail

BACKEND_IMAGE="harpda/ticketing-backend:${image_tag}"
FRONTEND_IMAGE="harpda/ticketing-frontend:${image_tag}"
SERVICE_PORT="${service_port}"

# DB 비밀번호는 RDS 가 Secrets Manager 에 보관한 값을 인스턴스 역할로 읽는다. 파일로 남기지 않는다
DB_PASSWORD="$(aws secretsmanager get-secret-value --region "${region}" --secret-id "${db_secret_arn}" \
  --query SecretString --output text | python3 -c 'import sys, json; print(json.load(sys.stdin)["password"])')"
export DB_PASSWORD

docker network inspect ticketing >/dev/null 2>&1 || docker network create ticketing

# 인스턴스 여러 대가 동시에 migrate 하면 시드가 겹쳐 공연 id 가 어긋난다.
# MySQL 이름 잠금을 잡은 인스턴스만 migrate 하고, 나머지는 잠금이 풀릴 때까지 기다린다.
# 잠금은 연결이 살아 있는 동안만 유지되므로 컨테이너를 지우면 바로 풀린다
docker rm -f migrate-lock >/dev/null 2>&1 || true
docker run -d --name migrate-lock -e MYSQL_PWD="$${DB_PASSWORD}" mysql:8.4 sh -c \
  "(echo \"SELECT GET_LOCK('ticketing-migrate', 900);\"; sleep 1800) | mysql --unbuffered -N -B -h ${db_host} -P ${db_port} -u ${db_user}" >/dev/null
for i in $(seq 1 200); do
  if [ "$(docker logs migrate-lock 2>/dev/null | head -n 1)" = "1" ]; then
    break
  fi
  if [ -z "$(docker ps -q --filter name=migrate-lock)" ]; then
    break
  fi
  sleep 5
done

# 테이블 생성과 시드. 여러 번 실행해도 안전하다. 실패하면 몇 번 다시 시도한다
MIGRATED=no
for i in 1 2 3 4 5; do
  if docker run --rm \
    -e DB_HOST="${db_host}" -e DB_PORT="${db_port}" -e DB_NAME="${db_name}" \
    -e DB_USER="${db_user}" -e DB_PASSWORD \
    "$${BACKEND_IMAGE}" migrate; then
    MIGRATED=yes
    break
  fi
  sleep 15
done

docker rm -f migrate-lock >/dev/null 2>&1 || true

if [ "$${MIGRATED}" != "yes" ]; then
  echo "migrate 실패"
  exit 1
fi

docker rm -f backend frontend >/dev/null 2>&1 || true

docker run -d --name backend --network ticketing --restart unless-stopped --memory 512m \
  -e DB_HOST="${db_host}" -e DB_PORT="${db_port}" -e DB_NAME="${db_name}" \
  -e DB_USER="${db_user}" -e DB_PASSWORD \
  -e REDIS_HOST="${redis_host}" -e REDIS_PORT="${redis_port}" \
  -e SESSION_COOKIE_SECURE=false \
  "$${BACKEND_IMAGE}"

echo "backend 준비 대기"
for i in $(seq 1 60); do
  if docker exec backend wget -q -O /dev/null http://127.0.0.1:8080/readyz; then
    break
  fi
  sleep 5
done

# nginx 는 시작할 때 backend 이름을 찾으므로 backend 가 뜬 뒤에 실행한다
docker run -d --name frontend --network ticketing --restart unless-stopped \
  -p "$${SERVICE_PORT}:8080" \
  "$${FRONTEND_IMAGE}"
SCRIPT
chmod 700 /opt/ticketing/start.sh

# 재부팅 후에도 실행되도록 systemd 서비스로 등록한다
cat > /etc/systemd/system/ticketing.service <<'UNIT'
[Unit]
Description=Mirinae Madang ticketing application
After=docker.service network-online.target
Requires=docker.service
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/opt/ticketing/start.sh
ExecStop=/usr/bin/docker stop frontend backend
TimeoutStartSec=900

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now ticketing.service
