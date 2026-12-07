#!/usr/bin/env bash
if [ -z "${BASH_VERSION:-}" ]; then
  exec bash "$0" "$@"
fi

set -Eeuo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${BASE_DIR}/.env"
COMPOSE_FILE="${BASE_DIR}/docker-compose.yml"

[[ -f "${ENV_FILE}" ]] || { echo "缺少 ${ENV_FILE}" >&2; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "未找到 docker" >&2; exit 1; }

if docker compose version >/dev/null 2>&1; then
  COMPOSE_COMMAND=(docker compose)
elif command -v docker-compose >/dev/null 2>&1 && docker-compose version >/dev/null 2>&1; then
  legacy_compose_version="$(docker-compose version --short 2>/dev/null | sed 's/^v//')"
  if [[ "${legacy_compose_version}" =~ ^1\.([0-9]+)\. ]] && (( BASH_REMATCH[1] < 27 )); then
    echo "docker-compose 版本过低：${legacy_compose_version}，至少需要 1.27.0" >&2
    exit 1
  fi
  COMPOSE_COMMAND=(docker-compose)
else
  echo "未找到 docker compose 或 docker-compose" >&2
  exit 1
fi

echo "停止 CMDB 全部服务..."
"${COMPOSE_COMMAND[@]}" --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" stop \
  cmdb-web cmdb-api cmdb-win sonarqube sonarqube-db victoriametrics victorialogs cmdb-redis cmdb-mysql
