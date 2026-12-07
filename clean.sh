#!/usr/bin/env bash
if [ -z "${BASH_VERSION:-}" ]; then
  exec bash "$0" "$@"
fi

set -Eeuo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${BASE_DIR}/.env"
COMPOSE_FILE="${BASE_DIR}/docker-compose.yml"
IMPORT_MARKER="${BASE_DIR}/.cmdb-imported"
RUNTIME_CONFIG="${BASE_DIR}/runtime/config.yaml"
PURGE_DATA=false

[[ -f "${ENV_FILE}" ]] || { echo "缺少 ${ENV_FILE}" >&2; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "未找到 docker" >&2; exit 1; }

# shellcheck disable=SC1090
source "${ENV_FILE}"
CMDB_DATA_DIR="${CMDB_DATA_DIR:-/data}"
CMDB_DATA_DIR="${CMDB_DATA_DIR%/}"
[[ -n "${CMDB_DATA_DIR}" && "${CMDB_DATA_DIR}" == /* && "${CMDB_DATA_DIR}" != "/" ]] || {
  echo "CMDB_DATA_DIR 必须是非根目录的绝对路径。" >&2
  exit 1
}

for argument in "$@"; do
  case "${argument}" in
    --purge-data)
      PURGE_DATA=true
      ;;
    --yes)
      ;;
    *)
      echo "未知参数：${argument}。支持 --yes 和 --purge-data。" >&2
      exit 1
      ;;
  esac
done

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

if [[ "${PURGE_DATA}" == "true" ]]; then
  prompt="确认卸载全部容器、网络、镜像，并删除 ${CMDB_DATA_DIR} 中的全部业务数据？[y/N] "
else
  prompt="确认卸载全部容器、网络和项目镜像？${CMDB_DATA_DIR} 中的数据会保留。[y/N] "
fi
if [[ " ${*} " != *" --yes "* ]]; then
  read -r -p "${prompt}" confirm
  [[ "${confirm}" =~ ^[Yy]$ ]] || { echo "已取消。"; exit 0; }
fi

if [[ "${PURGE_DATA}" == "true" ]]; then
  "${COMPOSE_COMMAND[@]}" --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" down \
    --volumes --remove-orphans --rmi all
else
  "${COMPOSE_COMMAND[@]}" --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" down \
    --remove-orphans --rmi all
fi
rm -f "${IMPORT_MARKER}" "${RUNTIME_CONFIG}"
if [[ "${PURGE_DATA}" == "true" ]]; then
  rm -rf -- "${CMDB_DATA_DIR}"
  echo "CMDB 容器、网络、项目镜像和 ${CMDB_DATA_DIR} 数据已全部清理。"
else
  echo "CMDB 容器、网络和项目镜像已清理；数据保留在 ${CMDB_DATA_DIR}。"
fi
