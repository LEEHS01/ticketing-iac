#!/bin/bash
# 미리내 마당(티켓 예매) 자동 배포. 인스턴스 한 대에 MySQL, Redis, backend, frontend 를 컨테이너로 실행한다.
# Terraform templatefile() 이 채우는 값: service_port, image_tag
# 셸 변수는 $${...} 로 적어야 Terraform 이 해석하지 않는다.
set -euo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1

dnf install -y docker
systemctl enable --now docker

install -d -m 700 /opt/ticketing

# 비밀번호는 코드에 두지 않고 인스턴스에서 처음 한 번만 만든다
if [ ! -f /opt/ticketing/secrets.env ]; then
  umask 077
  {
    echo "MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)"
    echo "DB_PASSWORD=$(openssl rand -hex 16)"
    echo "REDIS_PASSWORD=$(openssl rand -hex 16)"
  } > /opt/ticketing/secrets.env
fi

cat > /opt/ticketing/start.sh <<'SCRIPT'
#!/bin/bash
set -euo pipefail

set -a
source /opt/ticketing/secrets.env
set +a

BACKEND_IMAGE="harpda/ticketing-backend:${image_tag}"
FRONTEND_IMAGE="harpda/ticketing-frontend:${image_tag}"
SERVICE_PORT="${service_port}"

docker network inspect ticketing >/dev/null 2>&1 || docker network create ticketing

# MySQL: 데이터는 볼륨에 남기고 컨테이너는 있으면 다시 시작만 한다
if docker container inspect mysql >/dev/null 2>&1; then
  docker start mysql
else
  docker run -d --name mysql --network ticketing --restart unless-stopped \
    -v mysql-data:/var/lib/mysql \
    -e MYSQL_ROOT_PASSWORD -e MYSQL_DATABASE=ticketing \
    -e MYSQL_USER=ticketing -e MYSQL_PASSWORD="$${DB_PASSWORD}" \
    mysql:8.4 \
    --character-set-server=utf8mb4 --collation-server=utf8mb4_0900_ai_ci --default-time-zone=+00:00
fi

# Redis: 세션, 대기열, 좌석 선점처럼 짧게 사는 상태만 둔다
if docker container inspect redis >/dev/null 2>&1; then
  docker start redis
else
  docker run -d --name redis --network ticketing --restart unless-stopped \
    redis:7-alpine redis-server --requirepass "$${REDIS_PASSWORD}" --appendonly no
fi

echo "MySQL 준비 대기"
for i in $(seq 1 60); do
  if docker exec mysql mysqladmin ping -h 127.0.0.1 -uroot -p"$${MYSQL_ROOT_PASSWORD}" --silent >/dev/null 2>&1; then
    break
  fi
  sleep 5
done

# 테이블 생성과 시드. 여러 번 실행해도 안전하다
docker run --rm --network ticketing \
  -e DB_HOST=mysql -e DB_USER=ticketing -e DB_PASSWORD \
  "$${BACKEND_IMAGE}" migrate

docker rm -f backend frontend >/dev/null 2>&1 || true

docker run -d --name backend --network ticketing --restart unless-stopped --memory 512m \
  -e DB_HOST=mysql -e DB_USER=ticketing -e DB_PASSWORD \
  -e REDIS_HOST=redis -e REDIS_PASSWORD \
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
ExecStop=/usr/bin/docker stop frontend backend redis mysql
TimeoutStartSec=900

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now ticketing.service
