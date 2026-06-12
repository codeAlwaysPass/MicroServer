#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SQL_FILE="$ROOT_DIR/sql/init.sql"
MYSQL_HOST="${MYSQL_HOST:-127.0.0.1}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_USER="${MYSQL_USER:-root}"
APP_DB_USER="${APP_DB_USER:-cloud}"
APP_DB_PASSWORD="${APP_DB_PASSWORD:-123}"

find_mysql_client() {
  if [ -x /usr/local/mysql/bin/mysql ]; then
    echo /usr/local/mysql/bin/mysql
    return
  fi
  if command -v mysql >/dev/null 2>&1; then
    command -v mysql
    return
  fi
  echo ""
}

mysql_ping() {
  local password="$1"
  "$MYSQL_BIN" \
    --protocol=TCP \
    -h"$MYSQL_HOST" \
    -P"$MYSQL_PORT" \
    -u"$MYSQL_USER" \
    -p"$password" \
    -e "SELECT 1" >/dev/null 2>&1
}

MYSQL_BIN="$(find_mysql_client)"
if [ -z "$MYSQL_BIN" ]; then
  echo "未找到 mysql 客户端，请先安装 MySQL 或使用 Docker："
  echo "  cd \"$ROOT_DIR\" && docker compose up -d"
  exit 1
fi

echo "正在检测 MySQL 端口 ${MYSQL_HOST}:${MYSQL_PORT} ..."
if ! nc -z "$MYSQL_HOST" "$MYSQL_PORT" >/dev/null 2>&1; then
  echo "MySQL 端口未监听，请先启动数据库："
  echo ""
  echo "  sudo /usr/local/mysql/support-files/mysql.server start"
  echo "  或: cd \"$ROOT_DIR\" && docker compose up -d"
  exit 1
fi

MYSQL_PASSWORD="${MYSQL_PASSWORD:-}"
if [ -z "$MYSQL_PASSWORD" ]; then
  read -rsp "请输入 MySQL root 密码（直接回车则尝试 123）: " MYSQL_PASSWORD
  echo
  if [ -z "$MYSQL_PASSWORD" ]; then
    MYSQL_PASSWORD="123"
  fi
fi

if ! mysql_ping "$MYSQL_PASSWORD"; then
  echo ""
  echo "MySQL 已启动，但 root 密码不正确。"
  echo "请使用正确密码重试，例如："
  echo "  MYSQL_PASSWORD='你的root密码' ./scripts/setup-mysql.sh"
  exit 1
fi

echo "正在初始化 cloud_user / cloud_order 数据库..."
"$MYSQL_BIN" \
  --protocol=TCP \
  -h"$MYSQL_HOST" \
  -P"$MYSQL_PORT" \
  -u"$MYSQL_USER" \
  -p"$MYSQL_PASSWORD" < "$SQL_FILE"

echo "正在创建应用账号 ${APP_DB_USER}（密码 ${APP_DB_PASSWORD}）..."
"$MYSQL_BIN" \
  --protocol=TCP \
  -h"$MYSQL_HOST" \
  -P"$MYSQL_PORT" \
  -u"$MYSQL_USER" \
  -p"$MYSQL_PASSWORD" <<EOF
GRANT ALL PRIVILEGES ON cloud_user.* TO '${APP_DB_USER}'@'localhost' IDENTIFIED BY '${APP_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON cloud_order.* TO '${APP_DB_USER}'@'localhost' IDENTIFIED BY '${APP_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON cloud_user.* TO '${APP_DB_USER}'@'127.0.0.1' IDENTIFIED BY '${APP_DB_PASSWORD}';
GRANT ALL PRIVILEGES ON cloud_order.* TO '${APP_DB_USER}'@'127.0.0.1' IDENTIFIED BY '${APP_DB_PASSWORD}';
FLUSH PRIVILEGES;
EOF

echo "MySQL 初始化完成。"
echo "应用连接信息："
echo "  地址: ${MYSQL_HOST}:${MYSQL_PORT}"
echo "  用户名: ${APP_DB_USER}"
echo "  密码: ${APP_DB_PASSWORD}"
echo ""
echo "可验证："
echo "  $MYSQL_BIN -h$MYSQL_HOST -P$MYSQL_PORT -u$APP_DB_USER -p$APP_DB_PASSWORD -e \"USE cloud_user; SELECT * FROM tb_user;\""
