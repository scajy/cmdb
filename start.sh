#!/usr/bin/env bash
if [ "${CMDB_START_BASH_REEXEC:-0}" != "1" ]; then
  export CMDB_START_BASH_REEXEC=1
  exec bash "$0" "$@"
fi
unset CMDB_START_BASH_REEXEC

set -Eeuo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${BASE_DIR}/.env"
COMPOSE_FILE="${BASE_DIR}/docker-compose.yml"
RUNTIME_DIR="${BASE_DIR}/runtime"
RUNTIME_CONFIG="${RUNTIME_DIR}/config.yaml"
IMPORT_MARKER="${BASE_DIR}/.cmdb-imported"
REQUESTED_DEPLOY_PLATFORM="${4:-${DEPLOY_PLATFORM:-}}"
source "${BASE_DIR}/platform.sh"
source "${BASE_DIR}/images.sh"
SCRIPT_VERSION="v4.0"
SCRIPT_REVISION="2026-11-22.1"
COMPOSE_COMMAND=()
VERSION="${1:-}"
SERVER_ADDRESS="${2:-}"
REQUESTED_WEB_PORT="${3:-80}"
SERVICE_CHECK_FAILED=0

if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-}" != "dumb" ]]; then
  COLOR_RED=$'\033[1;31m'
  COLOR_GREEN=$'\033[1;32m'
  COLOR_YELLOW=$'\033[1;33m'
  COLOR_BLUE=$'\033[1;34m'
  COLOR_RESET=$'\033[0m'
else
  COLOR_RED=""
  COLOR_GREEN=""
  COLOR_YELLOW=""
  COLOR_BLUE=""
  COLOR_RESET=""
fi

log() {
  printf '%s  %s%s\n' "${COLOR_YELLOW}" "$*" "${COLOR_RESET}"
}

warn() {
  printf '%s⚠ %s%s\n' "${COLOR_YELLOW}" "$*" "${COLOR_RESET}" >&2
}

die() {
  printf '%s错误：%s%s\n' "${COLOR_RED}" "$*" "${COLOR_RESET}" >&2
  exit 1
}

success() {
  printf '%s✓ %s%s\n' "${COLOR_GREEN}" "$*" "${COLOR_RESET}"
}

step() {
  printf '%s步骤 %s: %s...%s\n' "${COLOR_BLUE}" "$1" "$2" "${COLOR_RESET}"
}

print_banner() {
  printf '%s========================================\n' "${COLOR_GREEN}"
  printf 'CMDB 服务启动脚本 %s\n' "${SCRIPT_VERSION}"
  printf '========================================%s\n' "${COLOR_RESET}"
}

print_configuration() {
  printf '\n配置信息:\n'
  printf '  镜像版本:     %s\n' "${VERSION}"
  printf '  服务器IP:     %s\n' "${SERVER_ADDRESS}"
  printf '  前端端口:     %s\n' "${WEB_PORT}"
  printf '  API端口:      %s\n' "${API_PORT}"
  printf '  MySQL端口:    %s\n' "${MYSQL_PORT}"
  printf '  PostgreSQL:   %s\n' "${POSTGRES_PORT}"
  printf '  Redis端口:    %s\n' "${REDIS_PORT}"
  printf '  VictoriaMetrics:   %s\n' "${VICTORIAMETRICS_PORT}"
  printf '  SonarQube:    %s\n' "${SONARQUBE_PORT}"
  printf '  Windows远程:  %s\n' "${GUACAMOLE_PORT}"
  printf '  Windows镜像:  %s\n' "${CMDB_WIN_IMAGE}"
  printf '  Runner镜像:   %s\n' "${CMDB_RUNNER_IMAGE}"
  printf '  数据目录:     %s\n' "${CMDB_DATA_DIR}"
  printf '  PostgreSQL存储: %s\n' "${SONARQUBE_POSTGRES_DATA_SOURCE}"
  printf '  PostgreSQL安全配置: %s\n' "${SONARQUBE_POSTGRES_SECURITY_OPT}"
  printf '  vm.max_map_count: %s\n' "${SONARQUBE_VM_MAX_MAP_COUNT}"
  printf '  脚本修订:     %s\n\n' "${SCRIPT_REVISION}"
}

pull_image() {
  local image="$1"
  local platform="${2:-${DEPLOY_PLATFORM}}"
  local attempt=1
  local max_attempts="${DOCKER_RETRY_COUNT:-3}"
  local output_file

  output_file="$(mktemp)"
  while true; do
    if docker pull --platform "${platform}" "${image}" 2>&1 | tee "${output_file}"; then
      rm -f "${output_file}"
      return 0
    fi

    if grep -Eqi 'manifest unknown|no matching manifest|pull access denied|repository does not exist|not found' "${output_file}"; then
      rm -f "${output_file}"
      die "镜像缺少 ${platform} 版本、名称不存在或无拉取权限：${image}。请先发布对应架构镜像。"
    fi

    if (( attempt >= max_attempts )); then
      rm -f "${output_file}"
      die "镜像拉取失败：${image}。"
    fi
    warn "镜像拉取失败，5 秒后重试（${attempt}/${max_attempts}）：${image}"
    attempt=$((attempt + 1))
    sleep 5
  done
}

usage() {
  local script_name
  script_name="$(basename "$0")"
  printf '用法: %s <version> <ip> [web_port] [auto|amd64|arm64]\n' "${script_name}"
  printf '\n参数说明:\n'
  printf '  version   - API、Web 镜像版本（例如: v1.0.0）\n'
  printf '  更换 HTTPS 证书后运行：%s reload-cert\n' "${script_name}"
  printf '  ip        - 服务器 IP 地址或域名（例如: 192.168.1.100、cmdb.example.com）\n'
  printf '  web_port  - 前端访问端口（可选，默认: 80）\n'
  printf '  platform  - 可选：auto（默认）、amd64、arm64\n'
  printf '\n示例:\n'
  printf '  %s v1.0.0 192.168.1.100\n' "${script_name}"
  printf '  %s v1.0.0 192.168.1.100 80 arm64\n' "${script_name}"
}

yaml_quote() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  value="${value//$'\n'/\\n}"
  printf '"%s"' "${value}"
}

update_env_value() {
  local key="$1"
  local value="$2"
  local temp_file

  temp_file="$(mktemp "${ENV_FILE}.tmp.XXXXXX")"
  awk -v key="${key}" -v value="${value}" '
    BEGIN { updated = 0 }
    index($0, key "=") == 1 {
      print key "=" value
      updated = 1
      next
    }
    { print }
    END {
      if (!updated) {
        print key "=" value
      }
    }
  ' "${ENV_FILE}" > "${temp_file}"
  cat "${temp_file}" > "${ENV_FILE}"
  rm -f "${temp_file}"
}

compose_cmd() {
  local files=(-f "${COMPOSE_FILE}")
  if [[ "${HTTPS_ENABLED:-false}" == true ]]; then
    files+=(-f "${BASE_DIR}/docker-compose.https.yml")
  fi
  "${COMPOSE_COMMAND[@]}" --env-file "${ENV_FILE}" "${files[@]}" "$@"
}

data_directory_has_content() {
  local directory="$1"
  [[ -n "$(find "${directory}" -mindepth 1 -print -quit 2>/dev/null)" ]]
}

persist_credential_secret() {
  local secret_file="${CMDB_DATA_DIR}/.cmdb-credential-secret"
  local persisted_secret=""
  local temp_file

  if [[ -s "${secret_file}" ]]; then
    persisted_secret="$(sed -n '1p' "${secret_file}")"
  fi
  if [[ -z "${persisted_secret}" && -z "${CREDENTIAL_SECRET:-}" && -f "${RUNTIME_CONFIG}" ]]; then
    persisted_secret="$(sed -n 's/^  credential_secret:[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' "${RUNTIME_CONFIG}" | head -n 1)"
  fi

  if [[ -z "${CREDENTIAL_SECRET:-}" && -n "${persisted_secret}" ]]; then
    CREDENTIAL_SECRET="${persisted_secret}"
    export CREDENTIAL_SECRET
  elif [[ -n "${persisted_secret}" && "${persisted_secret}" != "${CREDENTIAL_SECRET:-}" ]]; then
    die "CREDENTIAL_SECRET 与 ${CMDB_DATA_DIR}/.cmdb-credential-secret 不一致。请恢复历史密钥后重试；如需轮换密钥，请先完成凭据迁移。"
  fi
  [[ -n "${CREDENTIAL_SECRET:-}" ]] || die "CREDENTIAL_SECRET 不能为空。"
  [[ "${CREDENTIAL_SECRET}" != *$'\n'* && "${CREDENTIAL_SECRET}" != *$'\r'* ]] || die "CREDENTIAL_SECRET 不能包含换行符。"

  if [[ ! -d "${CMDB_DATA_DIR}" ]]; then
    install -d -m "${CMDB_DATA_DIR_MODE:-0777}" "${CMDB_DATA_DIR}" || die "无法创建凭据密钥目录：${CMDB_DATA_DIR}。"
  fi
  if [[ "${persisted_secret}" != "${CREDENTIAL_SECRET}" || ! -s "${secret_file}" ]]; then
    umask 077
    temp_file="$(mktemp "${secret_file}.tmp.XXXXXX")"
    printf '%s\n' "${CREDENTIAL_SECRET}" > "${temp_file}"
    chmod 600 "${temp_file}"
    mv -f -- "${temp_file}" "${secret_file}"
  else
    chmod 600 "${secret_file}" || die "无法收紧凭据密钥文件权限：${secret_file}。"
  fi
}

sonarqube_postgres_uses_named_volume() {
  [[ "${SONARQUBE_POSTGRES_DATA_SOURCE}" == "sonarqube-postgres-data" ]]
}

sonarqube_postgres_data_path() {
  if sonarqube_postgres_uses_named_volume; then
    printf '%s/sonarqube-postgres' "${CMDB_DATA_DIR}"
  else
    printf '%s' "${SONARQUBE_POSTGRES_DATA_SOURCE}"
  fi
}

sonarqube_postgres_storage_source() {
  if sonarqube_postgres_uses_named_volume; then
    printf '%s' "${SONARQUBE_POSTGRES_VOLUME_NAME}"
  else
    printf '%s' "${SONARQUBE_POSTGRES_DATA_SOURCE}"
  fi
}

sonarqube_postgres_storage_mount() {
  printf '%s:/var/lib/postgresql/data%s' \
    "$(sonarqube_postgres_storage_source)" \
    "${SONARQUBE_POSTGRES_VOLUME_SUFFIX}"
}

sonarqube_postgres_storage_label() {
  if sonarqube_postgres_uses_named_volume; then
    printf 'Docker 命名卷 %s' "${SONARQUBE_POSTGRES_VOLUME_NAME}"
  else
    printf '宿主机目录 %s' "${SONARQUBE_POSTGRES_DATA_SOURCE}"
  fi
}

sonarqube_postgres_data_identity() {
  if sonarqube_postgres_uses_named_volume; then
    printf 'volume:%s' "${SONARQUBE_POSTGRES_VOLUME_NAME}"
  else
    printf 'bind:%s' "$(sonarqube_postgres_data_path)"
  fi
}

postgres_sql_literal() {
  local value="$1"
  value="${value//\'/\'\'}"
  printf "'%s'" "${value}"
}

postgres_sql_identifier() {
  local value="$1"
  value="${value//\"/\"\"}"
  printf '"%s"' "${value}"
}

ensure_sonarqube_database() {
  local container_id admin_user candidate role_literal role_identifier password_literal database_literal database_identifier
  local role_exists database_exists is_superuser

  container_id="$(compose_cmd ps -q sonarqube-db 2>/dev/null || true)"
  [[ -n "${container_id}" ]] || die "找不到 SonarQube PostgreSQL 容器，无法创建 ${SONARQUBE_POSTGRES_DB} 数据库。"

  for candidate in "${SONARQUBE_POSTGRES_USER}" sonarqube postgres; do
    [[ -n "${candidate}" ]] || continue
    is_superuser="$(docker exec --user postgres "${container_id}" psql -U "${candidate}" -d postgres -Atqc "SELECT rolsuper::int FROM pg_roles WHERE rolname = current_user" 2>/dev/null || true)"
    if [[ "${is_superuser}" == "1" ]]; then
      admin_user="${candidate}"
      break
    fi
  done
  [[ -n "${admin_user:-}" ]] || die "无法识别 SonarQube PostgreSQL 管理用户。请确认数据卷原始 POSTGRES_USER，或使用全新数据卷。"

  role_literal="$(postgres_sql_literal "${SONARQUBE_POSTGRES_USER}")"
  role_identifier="$(postgres_sql_identifier "${SONARQUBE_POSTGRES_USER}")"
  password_literal="$(postgres_sql_literal "${SONARQUBE_POSTGRES_PASSWORD}")"
  database_literal="$(postgres_sql_literal "${SONARQUBE_POSTGRES_DB}")"
  database_identifier="$(postgres_sql_identifier "${SONARQUBE_POSTGRES_DB}")"

  role_exists="$(docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -Atqc "SELECT 1 FROM pg_roles WHERE rolname=${role_literal}" 2>/dev/null || true)"
  if [[ "${role_exists}" == "1" ]]; then
    docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -v ON_ERROR_STOP=1 -c "ALTER ROLE ${role_identifier} LOGIN PASSWORD ${password_literal}" >/dev/null || die "更新 SonarQube PostgreSQL 用户密码失败：${SONARQUBE_POSTGRES_USER}。"
  else
    docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -v ON_ERROR_STOP=1 -c "CREATE ROLE ${role_identifier} LOGIN PASSWORD ${password_literal}" >/dev/null || die "创建 SonarQube PostgreSQL 用户失败：${SONARQUBE_POSTGRES_USER}。"
  fi

  database_exists="$(docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -Atqc "SELECT 1 FROM pg_database WHERE datname=${database_literal}" 2>/dev/null || true)"
  if [[ "${database_exists}" == "1" ]]; then
    docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -v ON_ERROR_STOP=1 -c "ALTER DATABASE ${database_identifier} OWNER TO ${role_identifier}" >/dev/null || die "更新 SonarQube 数据库所有者失败：${SONARQUBE_POSTGRES_DB}。"
  else
    docker exec --user postgres "${container_id}" psql -U "${admin_user}" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE ${database_identifier} OWNER ${role_identifier}" >/dev/null || die "创建 SonarQube 数据库失败：${SONARQUBE_POSTGRES_DB}。"
  fi

  success "SonarQube PostgreSQL 已配置：${SONARQUBE_POSTGRES_USER}@${SONARQUBE_POSTGRES_HOST}:${SONARQUBE_POSTGRES_PORT}/${SONARQUBE_POSTGRES_DB}"
}

verify_sonarqube_external_database() {
  local sonarqube_container_id database_container_id jdbc_url table_count

  sonarqube_container_id="$(compose_cmd ps -q sonarqube 2>/dev/null || true)"
  database_container_id="$(compose_cmd ps -q sonarqube-db 2>/dev/null || true)"
  [[ -n "${sonarqube_container_id}" && -n "${database_container_id}" ]] || die "SonarQube 或 PostgreSQL 容器不存在，无法验证外部数据库。"

  jdbc_url="$(docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "${sonarqube_container_id}" 2>/dev/null | sed -n 's/^SONAR_JDBC_URL=//p' | head -n 1)"
  [[ "${jdbc_url}" == "jdbc:postgresql://${SONARQUBE_POSTGRES_HOST}:${SONARQUBE_POSTGRES_PORT}/${SONARQUBE_POSTGRES_DB}" ]] || \
    die "SonarQube JDBC 配置未生效，实际值：${jdbc_url:-未设置}。"

  table_count="$(docker exec --user postgres "${database_container_id}" psql -U "${SONARQUBE_POSTGRES_USER}" -d "${SONARQUBE_POSTGRES_DB}" -Atqc "SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public'" 2>/dev/null || true)"
  [[ "${table_count}" =~ ^[0-9]+$ && "${table_count}" -gt 0 ]] || die "SonarQube 已启动，但外部数据库 ${SONARQUBE_POSTGRES_DB} 中没有业务表，拒绝按成功处理。"

  success "SonarQube 已确认使用外部 PostgreSQL（${table_count} 张 public 表）"
}

verify_sonarqube_plugins() {
  local container_id plugin_name
  local expected_plugins=(
    creedengo-csharp-plugin-2.1.0.jar
    creedengo-java-plugin-2.2.0.jar
    creedengo-php-plugin-2.1.0.jar
    creedengo-python-plugin-2.3.0.jar
    creedengo-javascript-plugin-3.1.0.jar
    sonar-yaml-plugin-1.9.1.jar
    sonar-jqassistant-plugin-3.0.1-cmdb.1.jar
    sonar-l10n-zh-plugin-26.8.jar
  )

  container_id="$(compose_cmd ps -q sonarqube 2>/dev/null || true)"
  [[ -n "${container_id}" ]] || die "找不到 SonarQube 容器，无法验证插件。"
  for plugin_name in "${expected_plugins[@]}"; do
    docker exec "${container_id}" test -f "/opt/sonarqube/extensions/plugins/${plugin_name}" || \
      die "SonarQube 镜像缺少插件：${plugin_name}。"
  done

  success "SonarQube 已确认 ${#expected_plugins[@]} 个指定插件文件存在"
}

sonarqube_postgres_container_mount_info() {
  docker inspect \
    --format '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{.Type}}|{{.Name}}|{{.Source}}{{end}}{{end}}' \
    cmdb-sonarqube-db 2>/dev/null || true
}

sonarqube_postgres_storage_version() {
  docker run --rm --platform "${SONARQUBE_PLATFORM}" \
    --security-opt "${SONARQUBE_POSTGRES_SECURITY_OPT}" \
    --user root \
    --entrypoint sh \
    -v "$(sonarqube_postgres_storage_mount)" \
    "${SONARQUBE_POSTGRES_IMAGE}" \
    -ec 'if [ -f /var/lib/postgresql/data/PG_VERSION ]; then tr -d "[:space:]" < /var/lib/postgresql/data/PG_VERSION; fi'
}

sonarqube_postgres_storage_has_content() {
  docker run --rm --platform "${SONARQUBE_PLATFORM}" \
    --security-opt "${SONARQUBE_POSTGRES_SECURITY_OPT}" \
    --user root \
    --entrypoint sh \
    -v "$(sonarqube_postgres_storage_mount)" \
    "${SONARQUBE_POSTGRES_IMAGE}" \
    -ec 'find /var/lib/postgresql/data -mindepth 1 -print -quit 2>/dev/null'
}

ensure_data_directories() {
  local directory
  local data_mode="${CMDB_DATA_DIR_MODE:-0777}"

  [[ "${data_mode}" =~ ^0[0-7]{3}$ ]] || die "CMDB_DATA_DIR_MODE 必须是四位八进制权限，例如 0777。"
  install -d -m "${data_mode}" "${CMDB_DATA_DIR}" || die "无法创建数据目录：${CMDB_DATA_DIR}。请使用 root 执行或确认目录权限。"
  chmod "${data_mode}" "${CMDB_DATA_DIR}" || die "无法设置数据目录权限：${CMDB_DATA_DIR}。"
  for directory in \
    "${CMDB_DATA_DIR}/mysql" \
    "${CMDB_DATA_DIR}/redis" \
    "${CMDB_DATA_DIR}/uploads" \
    "${CMDB_DATA_DIR}/victorialogs" "${CMDB_DATA_DIR}/victoriametrics" \
    "${CMDB_DATA_DIR}/sonarqube-postgres" \
    "${CMDB_DATA_DIR}/sonarqube-data" \
    "${CMDB_DATA_DIR}/sonarqube-logs" \
    "${CMDB_DATA_DIR}/rdp-recordings" \
    "${CMDB_DATA_DIR}/rdp-drives"; do
    install -d -m "${data_mode}" "${directory}" || die "无法创建数据子目录：${directory}。"
    # PostgreSQL resets its own data directory to postgres:postgres 0700;
    # keep that database-specific mode while making all other data paths usable.
    if [[ "${directory}" != "${CMDB_DATA_DIR}/sonarqube-postgres" ]]; then
      chmod "${data_mode}" "${directory}" || die "无法设置数据子目录权限：${directory}。"
    fi
  done
  log "宿主机数据目录已准备：${CMDB_DATA_DIR}"
}


ensure_sonarqube_vm_max_map_count() {
  local current_value sysctl_directory sysctl_temp

  command -v sysctl >/dev/null 2>&1 || die "未找到 sysctl，无法设置 SonarQube 所需的 vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}。"
  current_value="$(sysctl -n vm.max_map_count 2>/dev/null || true)"
  [[ "${current_value}" =~ ^[0-9]+$ ]] || die "无法读取宿主机 vm.max_map_count。请使用 root 执行，并确认 /proc/sys/vm/max_map_count 可访问。"
  if (( 10#${current_value} < 10#${SONARQUBE_VM_MAX_MAP_COUNT} )); then
    log "设置 SonarQube 所需内核参数：vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}（当前 ${current_value}）"
    sysctl -w "vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}" >/dev/null || \
      die "无法设置 vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}。请使用 root 执行：sysctl -w vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}"
    current_value="$(sysctl -n vm.max_map_count 2>/dev/null || true)"
    [[ "${current_value}" =~ ^[0-9]+$ ]] && (( 10#${current_value} >= 10#${SONARQUBE_VM_MAX_MAP_COUNT} )) || \
      die "vm.max_map_count 设置后仍为 ${current_value:-unknown}，SonarQube 无法启动。"
  fi

  if [[ "${SONARQUBE_SYSCTL_PERSIST}" == "true" ]]; then
    sysctl_directory="${SONARQUBE_SYSCTL_FILE%/*}"
    install -d -m 0755 "${sysctl_directory}" || die "无法创建 sysctl 配置目录：${sysctl_directory}。"
    sysctl_temp="$(mktemp "${SONARQUBE_SYSCTL_FILE}.tmp.XXXXXX")" || die "无法创建 sysctl 临时配置文件。"
    printf 'vm.max_map_count = %s\n' "${SONARQUBE_VM_MAX_MAP_COUNT}" > "${sysctl_temp}"
    chmod 0644 "${sysctl_temp}"
    mv -f -- "${sysctl_temp}" "${SONARQUBE_SYSCTL_FILE}" || die "无法持久化 SonarQube 内核参数到 ${SONARQUBE_SYSCTL_FILE}。"
    log "SonarQube 内核参数已持久化：${SONARQUBE_SYSCTL_FILE}"
  fi
}

prepare_sonarqube_data() {
  local postgres_directory
  local version_file
  local existing_mount_info existing_mount_type existing_mount_name existing_mount_source
  local postgres_version postgres_major marker_source marker_file data_identity

  marker_file="${CMDB_DATA_DIR}/.sonarqube-postgres-data-source"
  data_identity="$(sonarqube_postgres_data_identity)"
  if [[ -s "${marker_file}" ]]; then
    marker_source="$(sed -n '1p' "${marker_file}")"
    [[ "${marker_source}" == "${data_identity}" ]] || die "SonarQube PostgreSQL 数据源已锁定为 ${marker_source}，当前配置为 ${data_identity}。为防止误启用空存储，启动已停止且未迁移或覆盖任何数据。"
  fi

  if sonarqube_postgres_uses_named_volume; then
    existing_mount_info="$(sonarqube_postgres_container_mount_info)"
    IFS='|' read -r existing_mount_type existing_mount_name existing_mount_source <<EOF
${existing_mount_info}
EOF
    if [[ "${existing_mount_type:-}" == "volume" && -n "${existing_mount_name:-}" && "${existing_mount_name}" != "${SONARQUBE_POSTGRES_VOLUME_NAME}" ]]; then
      die "现有 cmdb-sonarqube-db 仍使用旧 PostgreSQL 命名卷 ${existing_mount_name}，当前配置要求 ${SONARQUBE_POSTGRES_VOLUME_NAME}。请先备份旧卷，或将 SONARQUBE_POSTGRES_DATA_SOURCE 改回旧卷对应的配置。"
    fi
    if [[ "${existing_mount_type:-}" == "bind" && -n "${existing_mount_source:-}" && "${existing_mount_source}" != "${CMDB_DATA_DIR}/sonarqube-postgres" ]] && data_directory_has_content "${existing_mount_source}"; then
      die "现有 cmdb-sonarqube-db 仍使用旧绑定目录 ${existing_mount_source}，当前配置将切换到 Docker 命名卷 ${SONARQUBE_POSTGRES_VOLUME_NAME}。请先备份旧目录，或将 SONARQUBE_POSTGRES_DATA_SOURCE 改回旧目录。"
    fi
    postgres_directory="${CMDB_DATA_DIR}/sonarqube-postgres"
    if data_directory_has_content "${postgres_directory}"; then
      die "检测到旧 PostgreSQL 绑定目录 ${postgres_directory} 中存在数据，但当前配置使用 Docker 命名卷 ${SONARQUBE_POSTGRES_VOLUME_NAME}。为避免隐藏或覆盖旧数据，请先备份/迁移数据，或将 SONARQUBE_POSTGRES_DATA_SOURCE 改回 ${postgres_directory}。"
    fi
    return 0
  fi

  postgres_directory="$(sonarqube_postgres_data_path)"
  existing_mount_info="$(sonarqube_postgres_container_mount_info)"
  IFS='|' read -r existing_mount_type existing_mount_name existing_mount_source <<EOF
${existing_mount_info}
EOF
  if [[ "${existing_mount_type:-}" == "volume" ]]; then
    warn "现有 cmdb-sonarqube-db 仍挂载命名卷 ${existing_mount_name:-unknown}；本次将由 Compose 重建容器并改挂 ${postgres_directory}。旧命名卷不会读取、迁移或删除。"
  fi
  if [[ "${existing_mount_type:-}" == "bind" && -n "${existing_mount_source:-}" && "${existing_mount_source}" != "${postgres_directory}" ]]; then
    warn "现有 cmdb-sonarqube-db 仍挂载 ${existing_mount_source}；本次将由 Compose 重建容器并改挂 ${postgres_directory}。原目录不会读取、迁移或删除。"
  fi
  version_file="${postgres_directory}/PG_VERSION"
  data_directory_has_content "${postgres_directory}" || return 0
  if [[ -f "${version_file}" ]]; then
    postgres_version="$(tr -d '[:space:]' < "${version_file}")"
  else
    postgres_version=""
  fi
  postgres_major="${postgres_version%%.*}"
  [[ "${postgres_major}" == "${SONARQUBE_POSTGRES_MAJOR_VERSION}" ]] && return 0

  if [[ -n "${postgres_version}" ]]; then
    die "检测到 PostgreSQL ${postgres_version} 的 SonarQube 数据，但当前镜像固定为 PostgreSQL ${SONARQUBE_POSTGRES_MAJOR_VERSION}。为防止数据丢失，启动已停止且未迁移、清理或覆盖 ${postgres_directory}；请使用匹配的 PostgreSQL 镜像或按维护流程手工迁移。"
  fi
  die "检测到 SonarQube PostgreSQL 数据目录 ${postgres_directory} 非空但缺少 PG_VERSION，可能是上次初始化中断。为防止数据丢失，启动已停止且未迁移、清理或覆盖该目录；请先备份并按维护流程处理。"
}

verify_sonarqube_postgres_storage() {
  local postgres_directory probe_file probe_directory storage_mount postgres_version storage_content

  compose_cmd stop -t 30 sonarqube sonarqube-db >/dev/null 2>&1 || true

  if sonarqube_postgres_uses_named_volume; then
    compose_cmd create --force-recreate sonarqube-db >/dev/null || \
      die "无法创建 SonarQube PostgreSQL 容器和命名卷：${SONARQUBE_POSTGRES_VOLUME_NAME}。"
  else
    postgres_directory="$(sonarqube_postgres_data_path)"
    [[ -d "${postgres_directory}" ]] || die "SonarQube PostgreSQL 数据目录不存在：${postgres_directory}。"
    compose_cmd create --force-recreate sonarqube-db >/dev/null || \
      die "无法按当前绑定目录重建 SonarQube PostgreSQL 容器：${postgres_directory}。"
  fi

  storage_mount="$(sonarqube_postgres_storage_mount)"
  postgres_version="$(sonarqube_postgres_storage_version)" || die "无法读取 $(sonarqube_postgres_storage_label) 的 PG_VERSION。"
  storage_content="$(sonarqube_postgres_storage_has_content)" || die "无法检查 $(sonarqube_postgres_storage_label) 的内容。"
  if [[ -n "${storage_content}" && "${postgres_version}" != "${SONARQUBE_POSTGRES_MAJOR_VERSION}" ]]; then
    if [[ -n "${postgres_version}" ]]; then
      die "检测到 PostgreSQL ${postgres_version} 的 $(sonarqube_postgres_storage_label) 数据，但当前镜像固定为 PostgreSQL ${SONARQUBE_POSTGRES_MAJOR_VERSION}。为防止数据丢失，启动已停止且未迁移、清理或覆盖现有数据。"
    fi
    die "检测到 $(sonarqube_postgres_storage_label) 非空但缺少 PG_VERSION，可能是上次初始化中断。为防止数据丢失，启动已停止且未清理或覆盖现有数据。"
  fi

  if ! docker run --rm --platform "${SONARQUBE_PLATFORM}" \
    --security-opt "${SONARQUBE_POSTGRES_SECURITY_OPT}" \
    --user root \
    --entrypoint sh \
    -v "${storage_mount}" \
    "${SONARQUBE_POSTGRES_IMAGE}" \
    -ec 'if [ ! -e /var/lib/postgresql/data/PG_VERSION ] && [ -d /var/lib/postgresql/data/pg_wal ] && [ -z "$(find /var/lib/postgresql/data/pg_wal -mindepth 1 -print -quit)" ]; then rmdir /var/lib/postgresql/data/pg_wal; fi; chown -R postgres:postgres /var/lib/postgresql/data; chmod 700 /var/lib/postgresql/data; test "$(stat -c "%u:%g" /var/lib/postgresql/data)" = "$(id -u postgres):$(id -g postgres)"'; then
    show_sonarqube_postgres_storage_diagnostics
    die "$(sonarqube_postgres_storage_label) 无法由容器 root 用户修正为 postgres 所有者。请先备份数据，再将 Docker 根目录/卷迁移到本地 ext4 或 XFS，或设置 SONARQUBE_POSTGRES_DATA_SOURCE=/data/sonarqube-postgres 使用本地目录；不要直接删除现有卷。"
  fi

  probe_directory=".cmdb-postgres-storage-probe-${BASHPID}"
  probe_file="${probe_directory}/xlogtemp"
  if ! docker run --rm --platform "${SONARQUBE_PLATFORM}" \
    --security-opt "${SONARQUBE_POSTGRES_SECURITY_OPT}" \
    --user postgres \
    --entrypoint sh \
    -v "${storage_mount}" \
    "${SONARQUBE_POSTGRES_IMAGE}" \
    -ec "set -eu; mkdir /var/lib/postgresql/data/${probe_directory}; mkdir /var/lib/postgresql/data/${probe_directory}/pg_wal; touch /var/lib/postgresql/data/${probe_file}; ln /var/lib/postgresql/data/${probe_file} /var/lib/postgresql/data/${probe_directory}/pg_wal/000000010000000000000001; sync; rm -rf /var/lib/postgresql/data/${probe_directory}"; then
    show_sonarqube_postgres_storage_diagnostics
    die "$(sonarqube_postgres_storage_label) 拒绝 PostgreSQL 初始化所需的 WAL 硬链接操作（当前安全配置：${SONARQUBE_POSTGRES_SECURITY_OPT}）。请升级 Docker/libseccomp，或确认该目录位于支持硬链接的本地 ext4/XFS 文件系统；脚本未清理或覆盖现有数据。"
  fi

  local marker_file="${CMDB_DATA_DIR}/.sonarqube-postgres-data-source"
  if [[ ! -e "${marker_file}" ]]; then
    umask 077
    printf '%s\n' "$(sonarqube_postgres_data_identity)" > "${marker_file}" || die "无法记录 SonarQube PostgreSQL 数据源：${marker_file}。"
    chmod 600 "${marker_file}" || die "无法设置 SonarQube PostgreSQL 数据源记录权限：${marker_file}。"
  fi
}

container_mount_info() {
  local container_name="$1"
  local container_path="$2"
  docker inspect \
    --format "{{range .Mounts}}{{if eq .Destination \"${container_path}\"}}{{.Type}}|{{.Source}}{{end}}{{end}}" \
    "${container_name}" 2>/dev/null || true
}

legacy_container_mounts() {
  printf '%s\n' \
    "cmdb-mysql|/var/lib/mysql|${CMDB_DATA_DIR}/mysql" \
    "cmdb-redis|/data|${CMDB_DATA_DIR}/redis" \
    "cmdb-api|/app/uploads|${CMDB_DATA_DIR}/uploads"
}

legacy_named_volume_mounts() {
  local project_name="${COMPOSE_PROJECT_NAME:-go-cmdb}"
  printf '%s\n' \
    "${project_name}_cmdb-mysql-data|${CMDB_DATA_DIR}/mysql" \
    "${project_name}_cmdb-redis-data|${CMDB_DATA_DIR}/redis" \
    "${project_name}_cmdb-uploads|${CMDB_DATA_DIR}/uploads"
}

legacy_host_mounts() {
  printf '%s\n' \
    "${BASE_DIR}/../backend/runtime/rdp-recordings|${CMDB_DATA_DIR}/rdp-recordings" \
    "${BASE_DIR}/../backend/runtime/rdp-drives|${CMDB_DATA_DIR}/rdp-drives"
}

data_migration_required() {
  local container_name container_path target mount_info mount_type mount_source
  while IFS='|' read -r container_name container_path target; do
    data_directory_has_content "${target}" && continue
    mount_info="$(container_mount_info "${container_name}" "${container_path}")"
    IFS='|' read -r mount_type mount_source <<EOF
${mount_info}
EOF
    [[ "${mount_type:-}" == "volume" ]] && return 0
  done <<EOF
$(legacy_container_mounts)
EOF

  local volume_name volume_mountpoint
  while IFS='|' read -r volume_name target; do
    data_directory_has_content "${target}" && continue
    volume_mountpoint="$(docker volume inspect --format '{{.Mountpoint}}' "${volume_name}" 2>/dev/null || true)"
    [[ -n "${volume_mountpoint}" ]] && data_directory_has_content "${volume_mountpoint}" && return 0
  done <<EOF
$(legacy_named_volume_mounts)
EOF

  local source
  while IFS='|' read -r source target; do
    data_directory_has_content "${target}" && continue
    [[ -d "${source}" ]] && data_directory_has_content "${source}" && return 0
  done <<EOF
$(legacy_host_mounts)
EOF

  return 1
}

migrate_legacy_data() {
  local container_name container_path target mount_info mount_type mount_source
  local volume_name volume_mountpoint source

  data_migration_required || return 0
  warn "检测到 MySQL、Redis 或上传目录的旧存储，将迁移到 ${CMDB_DATA_DIR}；迁移期间会暂时停止服务。SonarQube 数据不在自动迁移范围内。"
  compose_cmd stop cmdb-web cmdb-api cmdb-win sonarqube sonarqube-db victoriametrics cmdb-redis cmdb-mysql >/dev/null 2>&1 || true

  while IFS='|' read -r container_name container_path target; do
    data_directory_has_content "${target}" && continue
    mount_info="$(container_mount_info "${container_name}" "${container_path}")"
    IFS='|' read -r mount_type mount_source <<EOF
${mount_info}
EOF
    [[ "${mount_type:-}" == "volume" ]] || continue
    docker cp "${container_name}:${container_path}/." "${target}/" || die "迁移 ${container_name}:${container_path} 到 ${target} 失败。"
    log "已迁移 ${container_name}:${container_path} -> ${target}"
  done <<EOF
$(legacy_container_mounts)
EOF

  while IFS='|' read -r volume_name target; do
    data_directory_has_content "${target}" && continue
    volume_mountpoint="$(docker volume inspect --format '{{.Mountpoint}}' "${volume_name}" 2>/dev/null || true)"
    [[ -n "${volume_mountpoint}" ]] || continue
    data_directory_has_content "${volume_mountpoint}" || continue
    cp -a "${volume_mountpoint}/." "${target}/" || die "迁移 Docker 数据卷 ${volume_name} 到 ${target} 失败。"
    log "已迁移 Docker 数据卷 ${volume_name} -> ${target}"
  done <<EOF
$(legacy_named_volume_mounts)
EOF

  while IFS='|' read -r source target; do
    data_directory_has_content "${target}" && continue
    [[ -d "${source}" ]] || continue
    data_directory_has_content "${source}" || continue
    cp -a "${source}/." "${target}/" || die "迁移旧目录 ${source} 到 ${target} 失败。"
    log "已迁移旧目录 ${source} -> ${target}"
  done <<EOF
$(legacy_host_mounts)
EOF
}

verify_deployment_bundle() {
  local services service
  services="$(compose_cmd config --services 2>/dev/null)" || die "docker-compose.yml 解析失败，请确认部署包文件完整。"
  for service in cmdb-mysql cmdb-redis sonarqube-db sonarqube victoriametrics victorialogs cmdb-win cmdb-api cmdb-web; do
    if ! printf '%s\n' "${services}" | grep -Fxq "${service}"; then
      die "部署包版本不一致：docker-compose.yml 缺少 ${service}。请同时更新 start.sh、docker-compose.yml 和 .env 后重试。"
    fi
  done
}

check_service_status() {
  local service="$1"
  local container_name="$2"
  local container_id state health

  container_id="$(compose_cmd ps -q "${service}" 2>/dev/null || true)"
  if [[ -z "${container_id}" ]]; then
    printf '✗ %s 未创建\n' "${container_name}"
    SERVICE_CHECK_FAILED=1
    return
  fi

  state="$(docker inspect --format '{{.State.Status}}' "${container_id}" 2>/dev/null || true)"
  health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "${container_id}" 2>/dev/null || true)"
  if [[ "${state}" == "running" && "${health}" != "unhealthy" && "${health}" != "starting" ]]; then
    success "${container_name} 运行中"
    return
  fi

  printf '✗ %s 状态异常（state=%s, health=%s）\n' "${container_name}" "${state:-unknown}" "${health:-none}"
  SERVICE_CHECK_FAILED=1
}

check_all_services() {
  SERVICE_CHECK_FAILED=0
  check_service_status cmdb-mysql cmdb-mysql
  check_service_status cmdb-redis cmdb-redis
  check_service_status sonarqube-db cmdb-sonarqube-db
  check_service_status sonarqube cmdb-sonarqube
  check_service_status victoriametrics cmdb-victoriametrics
  check_service_status victorialogs cmdb-victorialogs
  check_service_status cmdb-win cmdb-win
  check_service_status cmdb-api cmdb-api
  check_service_status cmdb-web cmdb-web

  if (( SERVICE_CHECK_FAILED != 0 )); then
    warn "部分服务未正常运行，当前容器状态如下："
    compose_cmd ps >&2 || true
    exit 1
  fi
}

wait_for_web_api() {
  local deadline=$((SECONDS + 120))
  local origin=http://127.0.0.1
  local probe=(wget -q -T 4)
  if [[ "${HTTPS_ENABLED:-false}" == true ]]; then
    origin=https://127.0.0.1
    probe+=(--no-check-certificate) # Internal readiness probe uses the loopback address.
  fi
  while (( SECONDS < deadline )); do
    if compose_cmd exec -T cmdb-web "${probe[@]}" -O /dev/null "${origin}/" &&
       compose_cmd exec -T cmdb-web "${probe[@]}" -O - "${origin}/api/v1/health" |
         grep -Eq '"status"[[:space:]]*:[[:space:]]*"ok"'; then
      return 0
    fi
    sleep 2
  done
  compose_cmd logs --tail=50 cmdb-web cmdb-api >&2 || true
  die "Web 首页或通过 Web 代理访问的 API 健康接口在 120 秒内未就绪。"
}

print_summary() {
  printf '\n%s========================================\n' "${COLOR_GREEN}"
  printf '✓ 所有服务启动成功!\n'
  printf '========================================%s\n' "${COLOR_RESET}"
  printf '\n访问地址:\n'
  printf '  前端:       %s%s%s\n' "${COLOR_GREEN}" "${FRONTEND_ORIGIN}" "${COLOR_RESET}"
  printf '  API:        %shttp://%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${API_PORT}" "${COLOR_RESET}"
  printf '  VictoriaMetrics: %shttp://%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${VICTORIAMETRICS_PORT}" "${COLOR_RESET}"
  printf '  SonarQube:  %shttp://%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${SONARQUBE_PORT}" "${COLOR_RESET}"
  printf '  Windows远程: %s%s/guacamole/%s\n' "${COLOR_GREEN}" "${rdp_origin}" "${COLOR_RESET}"
  printf '\n数据库连接:\n'
  printf '  MySQL:      %s%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${MYSQL_PORT}" "${COLOR_RESET}"
  printf '  PostgreSQL: %s%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${POSTGRES_PORT}" "${COLOR_RESET}"
  printf '  Redis:      %s%s:%s%s\n' "${COLOR_GREEN}" "${SERVER_ADDRESS}" "${REDIS_PORT}" "${COLOR_RESET}"
}

mysql_exec() {
  compose_cmd exec -T cmdb-mysql mysql \
    -uroot \
    -p"${MYSQL_ROOT_PASSWORD}" \
    --default-character-set=utf8mb4 \
    "${MYSQL_DATABASE}" "$@"
}

mysql_table_exists() {
  local table="$1"
  local count
  count="$(mysql_exec -N -B -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = '${table}';" 2>/dev/null || printf '0')"
  [[ "${count}" == "1" ]]
}

admin_password_hash() {
  local password="${ADMIN_PASSWORD:-}"
  local hashed_password

  [[ -n "${password}" ]] || die "初始化 admin 前，请在 .env 中设置 ADMIN_PASSWORD。"
  hashed_password="$(
    printf '%s' "${password}" |
      docker run --rm -i --platform "${DEPLOY_PLATFORM}" \
        --entrypoint /app/cmdb-password-hash \
        "${CMDB_API_IMAGE}"
  )" || die "生成 admin bcrypt 密码哈希失败。"

  case "${hashed_password}" in
    \$2a\$*|\$2b\$*|\$2y\$*) printf '%s' "${hashed_password}" ;;
    *) die "API 镜像返回了无效的 bcrypt 密码哈希。" ;;
  esac
}

sql_escape() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\'/\\\'}"
  printf '%s' "${value}"
}

generate_runtime_config() (
  mkdir -p "${RUNTIME_DIR}"
  local config_file
  config_file="$(mktemp "${RUNTIME_CONFIG}.tmp.XXXXXX")"
  trap 'rm -f -- "${config_file}"' EXIT

  local frontend_origin public_base_url agent_base_url victoriametrics_url metrics_push_url
  local browser_rdp_gateway_url browser_rdp_logout_url browser_rdp_json_secret
  local jwt_secret credential_secret redis_password db_host db_name db_user db_password heartbeat_token
  frontend_origin="$(yaml_quote "${FRONTEND_ORIGIN}")"
  public_base_url="$(yaml_quote "${CMDB_PUBLIC_BASE_URL}")"
  agent_base_url="$(yaml_quote "${CMDB_AGENT_BASE_URL}")"
  victoriametrics_url="$(yaml_quote "${CMDB_AGENT_VICTORIAMETRICS_URL}")"
  metrics_push_url="$(yaml_quote "${CMDB_AGENT_METRICS_PUSH_URL}")"
  jwt_secret="$(yaml_quote "${JWT_SECRET}")"
  credential_secret="$(yaml_quote "${CREDENTIAL_SECRET}")"
  redis_password="$(yaml_quote "${REDIS_PASSWORD}")"
  db_host="$(yaml_quote "cmdb-mysql")"
  db_name="$(yaml_quote "${MYSQL_DATABASE}")"
  db_user="$(yaml_quote "${MYSQL_USER}")"
  db_password="$(yaml_quote "${MYSQL_PASSWORD}")"
  heartbeat_token="$(yaml_quote "${CMDB_AGENT_HEARTBEAT_TOKEN}")"
  browser_rdp_gateway_url="$(yaml_quote "${rdp_origin}/guacamole/?data={json_auth_data}#/client/{client_id}")"
  browser_rdp_logout_url="$(yaml_quote "${rdp_origin}/guacamole/#/logout")"
  browser_rdp_json_secret="$(yaml_quote "${BROWSER_RDP_JSON_AUTH_SECRET}")"

  cat > "${config_file}" <<YAML
host: "0.0.0.0"
port: "3000"
frontend_origin: ${frontend_origin}

auth:
  jwt_secret: ${jwt_secret}
  credential_secret: ${credential_secret}
  jwt_ttl_minutes: ${JWT_TTL_MINUTES}

redis:
  enabled: true
  host: "cmdb-redis"
  port: "6379"
  password: ${redis_password}
  db: ${REDIS_DB}

database:
  host: ${db_host}
  port: "3306"
  name: ${db_name}
  user: ${db_user}
  password: ${db_password}
  charset: "utf8mb4"
  loc: "Asia/Shanghai"
  max_idle_conns: 10
  max_open_conns: 100

browser_rdp:
  enabled: true
  gateway_url: ${browser_rdp_gateway_url}
  logout_url: ${browser_rdp_logout_url}
  launch_method: "GET"
  default_port: 3389
  session_ttl_seconds: 300
  json_auth_secret: ${browser_rdp_json_secret}
  drive_path: "/app/runtime/rdp-drives"

cmdb_agent:
  public_base_url: ${public_base_url}
  agent_base_url: ${agent_base_url}
  advertise_host: $(yaml_quote "${SERVER_IP}")
  victorialogs_url: $(yaml_quote "${CMDB_VICTORIALOGS_URL}")
  victoriametrics_url: ${victoriametrics_url}
  metrics_push_url: ${metrics_push_url}
  prometheus_timeout_seconds: 5
  heartbeat_token: ${heartbeat_token}
  heartbeat_interval: "${CMDB_AGENT_HEARTBEAT_INTERVAL:-30s}"
  build_script: "scripts/build_cmdb-agent.sh"
  install_dir: "/opt/agent"
  binary_name: "cmdb-agent"
  service_name: "cmdb-agent.service"
  log_file: "/var/log/cmdb-agent.log"
  default_port: 18888
  heartbeat_grace_seconds: 90
  collect_interval: "${CMDB_AGENT_COLLECT_INTERVAL}"
  monitored_processes:
    - "nginx"
    - "mysql"
    - "redis"
    - "java"
    - "python"
    - "node"
    - "go"
    - "bash"
  monitored_endpoints: []
  ping_targets:
    - "8.8.8.8"
YAML
  mv -f -- "${config_file}" "${RUNTIME_CONFIG}"
  log "已生成后端配置：${RUNTIME_CONFIG}"
)

activate_pending_admin() {
  local admin_hash="$1"
  mysql_exec <<SQL
UPDATE users JOIN roles ON roles.id = users.role_id AND roles.name = 'admin'
SET users.enabled = 1, users.password = '${admin_hash}', users.updated_at = NOW()
WHERE users.account = 'admin' AND users.enabled = 0 AND users.password IS NULL;
SQL
}

initialize_imported_admin() {
  local admin_hash="$1" admin_email admin_phone
  if [[ "${KEEP_ONLY_ADMIN:-true}" != "true" ]]; then
    activate_pending_admin "${admin_hash}"
    return
  fi

  admin_email="$(sql_escape "${ADMIN_EMAIL:-admin@example.com}")"
  admin_phone="$(sql_escape "${ADMIN_PHONE:-}")"

  log "校准 admin 管理员及全部权限"
  mysql_exec <<SQL
START TRANSACTION;
INSERT INTO roles (name, display_name, project_groups, created_at, updated_at)
SELECT 'admin', '管理员', '[]', NOW(), NOW()
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE name = 'admin');

INSERT INTO users (
  account, username, avatar, enabled, department, position,
  phone, email, role_id, last_login_at, password, created_at, updated_at
)
SELECT
  'admin', '管理员', '', 1, '平台架构部', '系统管理员',
  '${admin_phone}', '${admin_email}', roles.id, '', '${admin_hash}', NOW(), NOW()
FROM roles
WHERE roles.name = 'admin'
  AND NOT EXISTS (SELECT 1 FROM users WHERE account = 'admin');

UPDATE users
JOIN roles ON roles.name = 'admin'
SET users.enabled = 1,
    users.role_id = roles.id,
    users.password = IF('${RESET_ADMIN_PASSWORD_AFTER_BOOT:-true}' = 'true' OR COALESCE(users.password, '') = '', '${admin_hash}', users.password),
    users.updated_at = NOW()
WHERE users.account = 'admin';

DELETE FROM users WHERE account <> 'admin';
INSERT IGNORE INTO role_permission_actions (role_id, permission_action_id)
SELECT roles.id, permission_actions.id
FROM roles
CROSS JOIN permission_actions
WHERE roles.name = 'admin';
COMMIT;
SQL

  local related_table
  for related_table in user_password_reset_tokens user_password_histories user_login_sessions user_mfa_challenges; do
    if mysql_table_exists "${related_table}"; then
      mysql_exec -e "DELETE FROM ${related_table} WHERE user_id NOT IN (SELECT id FROM users);"
    fi
  done
}

sync_basic_agent_urls() {
  local current_site_url victoriametrics_url metrics_push_url
  current_site_url="$(sql_escape "${FRONTEND_ORIGIN}")"
  victoriametrics_url="$(sql_escape "${CMDB_AGENT_VICTORIAMETRICS_URL}")"
  metrics_push_url="$(sql_escape "${CMDB_AGENT_METRICS_PUSH_URL}")"

  log "初始化缺少的日志和监控地址，保留已保存的基本设置"
  mysql_exec <<SQL
INSERT INTO system_settings (category, content, created_at, updated_at)
VALUES (
  'basic',
  JSON_OBJECT(
    'systemName', '运维管理平台',
    'platformShortName', 'CMDB',
    'defaultLanguage', 'zh-CN',
    'pageSize', 20,
    'currentSiteUrl', '${current_site_url}',
    'victoriaLogsUrl', '$(sql_escape "${CMDB_VICTORIALOGS_URL}")',
    'victoriaMetricsUrl', '${victoriametrics_url}',
    'metricsPushUrl', '${metrics_push_url}',
    'fileUploadLimit', 100,
    'documentUrl', '',
    'supportUrl', ''
  ),
  NOW(),
  NOW()
)
ON DUPLICATE KEY UPDATE
  content = JSON_INSERT(
    IF(JSON_VALID(content), content, JSON_OBJECT()),
    '$.victoriaLogsUrl', '$(sql_escape "${CMDB_VICTORIALOGS_URL}")',
    '$.victoriaMetricsUrl', '${victoriametrics_url}',
    '$.metricsPushUrl', '${metrics_push_url}'
  ),
  updated_at = NOW();
SQL
}

wait_for_mysql() {
  local timeout_seconds="${MYSQL_START_TIMEOUT_SECONDS:-300}"
  local interval_seconds=2
  local max_attempts=$((timeout_seconds / interval_seconds))
  local index container_state container_health restart_count exit_code auth_error

  for ((index = 1; index <= max_attempts; index++)); do
    container_state="$(docker inspect --format '{{.State.Status}}' cmdb-mysql 2>/dev/null || printf 'missing')"
    container_health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' cmdb-mysql 2>/dev/null || printf 'unknown')"
    restart_count="$(docker inspect --format '{{.RestartCount}}' cmdb-mysql 2>/dev/null || printf '0')"
    exit_code="$(docker inspect --format '{{.State.ExitCode}}' cmdb-mysql 2>/dev/null || printf '0')"

    case "${container_state}" in
      exited|dead)
        show_mysql_diagnostics
        check_mysql_cpu_compatibility
        die "MySQL 容器已退出：state=${container_state}, exit_code=${exit_code}。"
        ;;
      restarting)
        if (( index >= 3 )); then
          show_mysql_diagnostics
          check_mysql_cpu_compatibility
          die "MySQL 容器持续重启：restart_count=${restart_count}, exit_code=${exit_code}。"
        fi
        sleep "${interval_seconds}"
        continue
        ;;
      missing|created)
        sleep "${interval_seconds}"
        continue
        ;;
    esac

    if compose_cmd exec -T cmdb-mysql mysqladmin ping -h 127.0.0.1 --silent >/dev/null 2>&1; then
      if compose_cmd exec -T cmdb-mysql mysql \
        -h 127.0.0.1 \
        -uroot \
        -p"${MYSQL_ROOT_PASSWORD}" \
        -N -B \
        -e 'SELECT 1;' mysql >/dev/null 2>&1; then
        log "MySQL 已就绪"
        return 0
      fi

      auth_error="$(compose_cmd exec -T cmdb-mysql mysql \
        -h 127.0.0.1 \
        -uroot \
        -p"${MYSQL_ROOT_PASSWORD}" \
        -N -B \
        -e 'SELECT 1;' mysql 2>&1 || true)"
      show_mysql_diagnostics
      if [[ "${auth_error}" == *"Access denied"* ]]; then
        die "MySQL 已启动，但 root 密码不匹配。旧数据卷只认首次初始化密码；请改回原密码，或确认无需保留数据后执行 ./clean.sh --yes 再重新启动。"
      fi
      die "MySQL 已启动，但 root 登录检查失败：$(printf '%s' "${auth_error}" | tail -n 1)"
    fi

    if (( index % 10 == 0 )); then
      log "等待 MySQL：state=${container_state}, health=${container_health}, restart_count=${restart_count}"
    fi
    sleep "${interval_seconds}"
  done

  show_mysql_diagnostics
  check_mysql_cpu_compatibility
  die "MySQL 在 ${timeout_seconds} 秒内未就绪。"
}

show_mysql_diagnostics() {
  warn "MySQL 容器状态："
  compose_cmd ps cmdb-mysql >&2 || true
  warn "MySQL 最近日志："
  compose_cmd logs --tail=120 cmdb-mysql >&2 || true
}

show_sonarqube_database_diagnostics() {
  local container_id security_options

  warn "SonarQube PostgreSQL 容器状态："
  compose_cmd ps sonarqube-db >&2 || true
  container_id="$(compose_cmd ps -q sonarqube-db 2>/dev/null || true)"
  if [[ -n "${container_id}" ]]; then
    warn "SonarQube PostgreSQL 健康检查记录："
    docker inspect --format '{{range .State.Health.Log}}{{printf "%s exit=%d: %s\n" .End .ExitCode .Output}}{{end}}' "${container_id}" >&2 || true
    warn "SonarQube PostgreSQL 数据挂载信息："
    docker inspect --format '{{range .Mounts}}{{if eq .Destination "/var/lib/postgresql/data"}}{{printf "source=%s mode=%s\n" .Source .Mode}}{{end}}{{end}}' "${container_id}" >&2 || true
    security_options="$(docker inspect --format '{{json .HostConfig.SecurityOpt}}' "${container_id}" 2>/dev/null || true)"
    warn "SonarQube PostgreSQL 容器安全配置：${security_options:-unknown}"
  fi
  show_sonarqube_postgres_storage_diagnostics
  if command -v getenforce >/dev/null 2>&1; then
    log "宿主机 SELinux 状态：$(getenforce 2>/dev/null || printf 'unknown')"
  fi
  warn "SonarQube PostgreSQL 最近日志："
  compose_cmd logs --tail=160 sonarqube-db >&2 || true
}

show_sonarqube_postgres_storage_diagnostics() {
  local storage_path mountpoint filesystem

  if sonarqube_postgres_uses_named_volume; then
    warn "SonarQube PostgreSQL 卷驱动信息："
    docker volume inspect --format 'driver={{.Driver}} mountpoint={{.Mountpoint}} options={{json .Options}}' "${SONARQUBE_POSTGRES_VOLUME_NAME}" >&2 || true
    mountpoint="$(docker volume inspect --format '{{.Mountpoint}}' "${SONARQUBE_POSTGRES_VOLUME_NAME}" 2>/dev/null || true)"
    storage_path="${mountpoint}"
  else
    storage_path="$(sonarqube_postgres_data_path)"
  fi
  [[ -n "${storage_path}" && -d "${storage_path}" ]] || return 0
  if command -v findmnt >/dev/null 2>&1; then
    warn "SonarQube PostgreSQL 底层文件系统："
    findmnt -T "${storage_path}" -o TARGET,SOURCE,FSTYPE,OPTIONS >&2 || true
  fi
  if command -v stat >/dev/null 2>&1; then
    filesystem="$(stat -f -c '%T' "${storage_path}" 2>/dev/null || true)"
    warn "SonarQube PostgreSQL 存储目录：${storage_path}（文件系统：${filesystem:-unknown}）"
  fi
}

wait_for_sonarqube_database() {
  local timeout_seconds="${SONARQUBE_POSTGRES_START_TIMEOUT_SECONDS:-180}"
  local interval_seconds=3
  local elapsed=0
  local container_id state health restart_count database_logs

  while (( elapsed < timeout_seconds )); do
    container_id="$(compose_cmd ps -q sonarqube-db 2>/dev/null || true)"
    if [[ -n "${container_id}" ]]; then
      state="$(docker inspect --format '{{.State.Status}}' "${container_id}" 2>/dev/null || true)"
      health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "${container_id}" 2>/dev/null || true)"
      restart_count="$(docker inspect --format '{{.RestartCount}}' "${container_id}" 2>/dev/null || printf '0')"
      if [[ "${state}" == "running" && "${health}" == "healthy" ]]; then
        success "SonarQube PostgreSQL 已就绪"
        return 0
      fi
      if [[ "${state}" == "running" && "${health}" == "unhealthy" ]]; then
        database_logs="$(compose_cmd logs --tail=160 sonarqube-db 2>&1 || true)"
        show_sonarqube_database_diagnostics
        if [[ "${database_logs}" == *"database files are incompatible with server"* || "${database_logs}" == *"initialized by PostgreSQL version"* ]]; then
          die "SonarQube PostgreSQL 数据版本与 PostgreSQL ${SONARQUBE_POSTGRES_MAJOR_VERSION} 不兼容。启动已停止且未迁移、清理或覆盖 ${CMDB_DATA_DIR}/sonarqube-postgres；请先人工备份并按维护流程升级或迁移。"
        fi
        if [[ "${database_logs}" == *'directory "/var/lib/postgresql/data" exists but is not empty'* ]]; then
          die "SonarQube PostgreSQL 存储非空但不是完整数据库。启动已停止且未清理或覆盖现有数据；请先检查并备份该目录。"
        fi
        if [[ "${database_logs}" == *"Permission denied"* || "${database_logs}" == *"wrong ownership"* || "${database_logs}" == *"Operation not permitted"* ]]; then
          die "$(sonarqube_postgres_storage_label) 不可写。请确认容器内 postgres 用户可写入数据目录，并检查 NFS/CIFS、SELinux 和 Docker volume driver。"
        fi
        die "SonarQube PostgreSQL 健康检查失败，请根据上方健康检查记录和容器日志处理。"
      fi
      if [[ "${state}" == "restarting" || "${state}" == "exited" || "${state}" == "dead" ]]; then
        database_logs="$(compose_cmd logs --tail=160 sonarqube-db 2>&1 || true)"
        show_sonarqube_database_diagnostics
        if [[ "${database_logs}" == *"database files are incompatible with server"* || "${database_logs}" == *"initialized by PostgreSQL version"* ]]; then
          die "SonarQube PostgreSQL 数据版本与 PostgreSQL ${SONARQUBE_POSTGRES_MAJOR_VERSION} 不兼容。启动已停止且未迁移、清理或覆盖 ${CMDB_DATA_DIR}/sonarqube-postgres；请先人工备份并按维护流程升级或迁移。"
        fi
        if [[ "${database_logs}" == *'directory "/var/lib/postgresql/data" exists but is not empty'* ]]; then
          die "SonarQube PostgreSQL 存储非空但不是完整数据库。启动已停止且未清理或覆盖现有数据；请先检查并备份该目录。"
        fi
        if [[ "${database_logs}" == *"Permission denied"* || "${database_logs}" == *"wrong ownership"* || "${database_logs}" == *"Operation not permitted"* ]]; then
          die "$(sonarqube_postgres_storage_label) 不可写。请确认容器内 postgres 用户可写入数据目录，并检查 NFS/CIFS、SELinux 和 Docker volume driver。"
        fi
        die "SonarQube PostgreSQL 启动失败（state=${state:-unknown}, restart_count=${restart_count:-0}）。"
      fi
    fi
    sleep "${interval_seconds}"
    elapsed=$((elapsed + interval_seconds))
  done

  show_sonarqube_database_diagnostics
  die "SonarQube PostgreSQL 在 ${timeout_seconds} 秒内未就绪。"
}

check_mysql_cpu_compatibility() {
  local mysql_logs
  mysql_logs="$(compose_cmd logs --tail=120 cmdb-mysql 2>&1 || true)"
  if [[ "${mysql_logs}" == *"CPU does not support x86-64-v2"* ]]; then
    die "当前 CPU 不支持 MySQL 镜像要求的指令集；部署已固定使用 registry.cn-chengdu.aliyuncs.com/sc_cd/mysql:5.7。"
  fi
}

wait_for_sonarqube() {
  local timeout_seconds="${SONARQUBE_START_TIMEOUT_SECONDS:-720}"
  local interval_seconds=5
  local elapsed=0
  local container_id state health sonarqube_logs

  while (( elapsed < timeout_seconds )); do
    container_id="$(compose_cmd ps -q sonarqube 2>/dev/null || true)"
    if [[ -n "${container_id}" ]]; then
      state="$(docker inspect --format '{{.State.Status}}' "${container_id}" 2>/dev/null || true)"
      health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "${container_id}" 2>/dev/null || true)"
      if [[ "${state}" == "running" && "${health}" == "healthy" ]]; then
        success "SonarQube 已就绪"
        return 0
      fi
      if [[ "${state}" == "exited" || "${state}" == "dead" ]]; then
        compose_cmd logs --tail=160 sonarqube sonarqube-db >&2 || true
        die "SonarQube 启动失败。"
      fi
    fi
    if (( elapsed > 0 && elapsed % 30 == 0 )); then
      sonarqube_logs="$(compose_cmd logs --tail=120 sonarqube 2>&1 || true)"
      if [[ "${sonarqube_logs}" == *"vm.max_map_count"* && "${sonarqube_logs}" == *"is too low"* ]]; then
        compose_cmd logs --tail=160 sonarqube sonarqube-db >&2 || true
        die "宿主机 vm.max_map_count 过低，SonarQube 要求至少 ${SONARQUBE_VM_MAX_MAP_COUNT}。请使用 root 执行 sysctl -w vm.max_map_count=${SONARQUBE_VM_MAX_MAP_COUNT}，然后重新启动。"
      fi
      log "等待 SonarQube：state=${state:-unknown}, health=${health:-none}"
    fi
    sleep "${interval_seconds}"
    elapsed=$((elapsed + interval_seconds))
  done

  compose_cmd logs --tail=160 sonarqube sonarqube-db >&2 || true
  die "SonarQube 在 ${timeout_seconds} 秒内未达到 UP 状态。"
}

start_sonarqube_stack() {
  if ! compose_cmd up -d --remove-orphans sonarqube-db victoriametrics victorialogs cmdb-win; then
    show_sonarqube_database_diagnostics
    die "SonarQube 依赖服务启动命令失败。"
  fi
  wait_for_sonarqube_database
  ensure_sonarqube_database
  if ! compose_cmd up -d --remove-orphans sonarqube; then
    compose_cmd logs --tail=160 sonarqube sonarqube-db >&2 || true
    die "SonarQube 容器启动命令失败。"
  fi
  wait_for_sonarqube
  verify_sonarqube_plugins
  verify_sonarqube_external_database
}

ensure_image() {
  local image="$1" pull_latest="${2:-false}" platform="${3:-${DEPLOY_PLATFORM}}" image_platform
  image_platform="$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "${image}" 2>/dev/null || true)"
  if [[ "${pull_latest}" == true || "${image_platform}" != "${platform}" ]]; then
    log "拉取 ${platform} 镜像：${image}"
    pull_image "${image}" "${platform}"
  fi
  image_platform="$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "${image}" 2>/dev/null || true)"
  if [[ "${image_platform}" == "${platform}" ]]; then return 0; fi
  if [[ -z "${image_platform}" || "${image_platform}" == / ]]; then
    warn "${image} 使用多平台索引，由 Compose platform=${platform} 选择架构。"
    return 0
  fi
  die "镜像架构不匹配：${image}=${image_platform}，要求 ${platform}。"
}


import_database() {
  local sql_file="${BASE_DIR}/mysql/init/01-cmdb.sql"
  local admin_hash pending_admin
  [[ "${AUTO_IMPORT_ON_START:-true}" == "true" ]] || return 0
  [[ -s "${sql_file}" ]] || die "初始化 SQL 不存在或为空：${sql_file}"

  if [[ "${FORCE_IMPORT:-false}" != "true" ]] && mysql_table_exists users; then
    if mysql_table_exists roles; then
      pending_admin="$(mysql_exec -N -B -e "SELECT COUNT(*) FROM users JOIN roles ON roles.id = users.role_id AND roles.name = 'admin' WHERE users.account = 'admin' AND users.enabled = 0 AND users.password IS NULL;")"
      if [[ "${pending_admin}" == "1" ]]; then
        admin_hash="$(admin_password_hash)"
        activate_pending_admin "${admin_hash}"
      fi
    fi
    warn "数据库已初始化，跳过初始化 SQL；本次执行按更新处理，不覆盖现有数据。"
    return 0
  fi

  if [[ "${FORCE_IMPORT:-false}" == "true" ]]; then
    warn "FORCE_IMPORT=true，将覆盖导入初始化 SQL；现有业务数据可能丢失。"
  fi
  admin_hash="$(admin_password_hash)"
  log "导入数据库：${sql_file}"
  mysql_exec < "${sql_file}"
  initialize_imported_admin "${admin_hash}"
  date '+%Y-%m-%d %H:%M:%S' > "${IMPORT_MARKER}"
}

validate_https_files() {
  local key path cert_public key_public
  export HTTPS_PORT="${HTTPS_PORT:-443}"
  [[ "${HTTPS_PORT}" =~ ^[1-9][0-9]{0,4}$ ]] && (( HTTPS_PORT <= 65535 && HTTPS_PORT != 10#${WEB_PORT} )) || die "HTTPS_PORT 必须是 1–65535 之间的端口，并与 HTTP 端口不同。"
  for key in HTTPS_CERT_FILE HTTPS_KEY_FILE; do
    path="${!key:-}"
    [[ -n "${path}" ]] || die "请在 .env 中配置 ${key}。"
    [[ "${path}" == /* ]] || path="${BASE_DIR}/${path}"
    [[ -f "${path}" && -r "${path}" ]] || die "${key} 指定的文件不存在或不可读。"
    export "${key}=${path}"
  done
  cert_public="$(openssl x509 -in "${HTTPS_CERT_FILE}" -pubkey -noout)" || die "无法读取 PEM 证书。"
  key_public="$(openssl pkey -in "${HTTPS_KEY_FILE}" -passin pass: -pubout)" || die "需要可读取的无口令 PEM 私钥。"
  [[ "${cert_public}" == "${key_public}" ]] || die "HTTPS 私钥与证书不匹配。"
}

reload_site_certificate() {
  cd "${BASE_DIR}"
  [[ -f "${ENV_FILE}" ]] || die "请先完成 HTTPS 部署。"
  source "${ENV_FILE}"
  [[ "${HTTPS_ENABLED:-false}" == true && "${FRONTEND_ORIGIN:-}" == https://* ]] || die "请先用常规部署命令启用 HTTPS。"
  validate_https_files
  openssl x509 -in "${HTTPS_CERT_FILE}" -checkend 0 -noout >/dev/null || die "新证书已过期。"
  if docker compose version >/dev/null 2>&1; then
    COMPOSE_COMMAND=(docker compose)
  else
    command -v docker-compose >/dev/null || die "找不到 Docker Compose。"
    COMPOSE_COMMAND=(docker-compose)
  fi
  local expected served container_id attempt
  expected="$(openssl x509 -in "${HTTPS_CERT_FILE}" -noout -sha256 -fingerprint)"
  container_id="$(compose_cmd ps -q cmdb-web)"
  [[ -n "${container_id}" ]] || die "当前部署没有运行中的 cmdb-web。"
  # A renewal tool can atomically replace either source file. Single-file
  # bind mounts then still point at the old inode until Web is recreated.
  if docker exec "${container_id}" cat /etc/nginx/tls/fullchain.pem | cmp -s - "${HTTPS_CERT_FILE}" &&
     docker exec "${container_id}" cat /etc/nginx/tls/privkey.pem | cmp -s - "${HTTPS_KEY_FILE}"; then
    docker exec "${container_id}" nginx -t && docker exec "${container_id}" nginx -s reload || die "Nginx 校验或重载失败。"
  else
    compose_cmd up -d --no-deps --force-recreate cmdb-web || die "Web 容器重新挂载证书失败。"
  fi
  for ((attempt=0; attempt<15; attempt++)); do
    served="$({ openssl s_client -connect "127.0.0.1:${HTTPS_PORT}" -servername "${SERVER_IP}" </dev/null 2>/dev/null || true; } |
      openssl x509 -noout -sha256 -fingerprint 2>/dev/null)" || served=""
    if [[ "${served}" == "${expected}" ]]; then
      success "已验证 HTTPS 入口正在使用指定证书。"
      return
    fi
    sleep 1
  done
  die "HTTPS 入口未返回指定证书，请检查 cmdb-web 日志。"
}

if [[ "${1:-}" == reload-cert ]]; then
  (( $# == 1 )) || die "用法：./start.sh reload-cert"
  reload_site_certificate
  exit 0
fi

if (( $# < 2 )); then
  printf '%s错误：参数不足%s\n' "${COLOR_RED}" "${COLOR_RESET}" >&2
  usage
  exit 1
fi
if [[ "${VERSION}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  usage
  die "第一个参数必须是镜像版本，但收到的是 IP：${VERSION}。正确示例：./start.sh v1.0.0 ${VERSION} 80"
fi
(( $# <= 4 )) || die "最多接受版本、IP、端口和架构四个参数。"
[[ "${VERSION}" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "镜像版本格式不合法：${VERSION}。"
[[ "${SERVER_ADDRESS}" =~ ^[A-Za-z0-9.-]+$ ]] || die "服务器地址只能是 IPv4 或域名，不能包含协议、路径或空白字符。"
[[ "${REQUESTED_WEB_PORT}" =~ ^[0-9]+$ ]] || die "前端端口必须是数字。"
(( REQUESTED_WEB_PORT >= 1 && REQUESTED_WEB_PORT <= 65535 )) || die "前端端口范围必须是 1-65535。"
write_default_env() {
  cat <<'CMDB_DEFAULT_ENV'
# 首次安装先设置管理员密码，按需修改数据目录和 HTTPS。脚本会根据启动参数填写访问地址。
# 密码和密钥可保留模板中的 AUTO 标记，首次启动会生成本机专用值。升级请沿用原 .env。
# 商业授权在平台的「系统设置 → 授权管理」中激活。下面的认证密钥用于登录、远程连接和 Agent 通信。

# —— 安装位置和数据 ——
# 同一套 CMDB 在 Docker Compose 中使用的项目名。单套部署保留 go-cmdb，升级时沿用原名，以便找到原来的卷。
COMPOSE_PROJECT_NAME=go-cmdb
# 数据保存在服务器上的哪个目录。默认 /data；如已挂载数据盘，可在首次安装前填绝对路径，例如 /mnt/cmdb。升级时沿用原目录。
CMDB_DATA_DIR=/data
# 脚本准备数据目录时使用的 Linux 权限，填四位八进制数。默认 0777 允许所有本机用户读写；收紧权限时需确保容器账号仍能写入。
CMDB_DATA_DIR_MODE=0777

# —— 镜像和处理器架构 ——
# 提供后台接口的镜像地址。运行 start.sh 时会按第一个参数选择版本；升级 API 请改启动命令中的版本号。
CMDB_API_IMAGE=cmdb-api:local
# 提供网页界面的镜像地址。运行 start.sh 时与 API 一起按第一个参数选择版本。
CMDB_WEB_IMAGE=cmdb-web:local
# 容器运行在哪种处理器上。普通安装留空自动识别；需要指定时，Intel/AMD 64 位选 amd64，ARM 64 位选 arm64。启动命令第四个参数优先。
DEPLOY_PLATFORM=
# 网页 Windows 远程桌面网关使用的处理器架构。留空跟随部署架构；仅在该镜像需要其他架构时单独填写。
CMDB_WIN_PLATFORM=
# 流水线执行构建任务时使用的处理器架构。留空跟随部署架构；仅在构建环境需要其他架构时单独填写。
CMDB_RUNNER_PLATFORM=
# 启动时是否拉取 API 和 Web 镜像。true 会拉取；false 复用本地同架构镜像，本地缺失或架构不匹配时仍会拉取。
PULL_BUSINESS_IMAGES=true
# 对支持重试的 Docker 操作，最多尝试几次。默认 3 次，镜像仓库网络偶尔中断时可适当增加。
DOCKER_RETRY_COUNT=3

# —— 浏览器、Agent 和监控服务的地址 ——
# 用户打开网页时连接的 HTTP 端口。由 start.sh 第三个参数写入，例如命令末尾填 8080。启用 HTTPS 后，此端口负责跳转。
WEB_PORT=80
# 平台后端接口在服务器上的端口。一键部署固定使用 3000；修改网页入口请调整 WEB_PORT 或 HTTPS_PORT。
API_PORT=3000
# 用户和 Agent 能访问的服务器 IP 或域名。由 start.sh 第二个参数写入，例如 cmdb.example.com；命令参数中只填地址。
SERVER_IP=127.0.0.1
# 浏览器访问平台的完整地址，由脚本生成。启用 HTTPS 后类似 https://cmdb.example.com，自定义端口会体现在地址中。
FRONTEND_ORIGIN=http://127.0.0.1
# 平台生成对外链接时使用的地址。由脚本生成，HTTP 部署默认指向 API，启用 HTTPS 时指向 HTTPS 入口。
CMDB_PUBLIC_BASE_URL=http://127.0.0.1:3000
# 被管理主机上的 Agent 连接平台 API 的地址。脚本按服务器地址和 3000 端口生成；需要从 Agent 所在网络访问。
CMDB_AGENT_BASE_URL=http://127.0.0.1:3000
# Agent 访问指标存储 VictoriaMetrics 的地址。脚本按部署地址和 8428 端口生成。跨主机推送时，该地址需从 Agent 所在网络可达。
CMDB_AGENT_VICTORIAMETRICS_URL=http://127.0.0.1:8428
# Agent 采用直推模式时往哪里发送指标。脚本从上面的 VictoriaMetrics 地址生成，通常无需单独填写。
CMDB_AGENT_METRICS_PUSH_URL=http://127.0.0.1:8428
# 平台后端从哪里读取指标。随包部署保留容器服务地址；若使用独立 VictoriaMetrics，填后端能访问且存有这些指标的地址。
CMDB_VICTORIAMETRICS_QUERY_URL=http://victoriametrics:8428
# 日志服务 VictoriaLogs 的访问地址。使用随包服务时可留空，脚本按部署地址和 9428 端口生成；外部服务填完整 URL。
CMDB_VICTORIALOGS_URL=
# 后端把访问日志写到哪里。默认按部署配置选择日志服务；如后端需通过单独的内网地址写入，取消注释并填写完整 URL。
# CMDB_VICTORIALOGS_WRITE_URL=http://victorialogs:9428
# 日志端口在服务器的哪张网卡接收连接。0.0.0.0 表示所有 IPv4 网卡；如只需内网采集，填 Agent 能访问的本机内网 IP。
VICTORIALOGS_BIND_IP=0.0.0.0

# —— CMDB 的 MySQL 数据库 ——
# 存放 CMDB 业务表的数据库名称。随包数据库使用 go-cmdb；升级时填已有库名。
MYSQL_DATABASE=go-cmdb
# 平台 API 登录 MySQL 使用的业务账号。默认 cmdb；已有部署应与数据库内的账号一致。
MYSQL_USER=cmdb
# 数据库管理员 root 的密码，安装脚本初始化和维护数据库时使用。首次可保留 AUTO 标记生成随机密码；升级沿用原密码。
MYSQL_ROOT_PASSWORD=cmdb-mysql-root-AUTO
# 平台 API 用 MYSQL_USER 登录数据库时的密码。首次可自动生成；已有部署改密码时需同时更新数据库账号。
MYSQL_PASSWORD=cmdb-mysql-AUTO
# 启动时最多等待数据库几秒。300 表示 5 分钟；磁盘较慢或数据库恢复时间较长时可调大。
MYSQL_START_TIMEOUT_SECONDS=300

# —— Redis 缓存 ——
# 平台连接 Redis 缓存的密码。首次可保留 AUTO 标记自动生成；升级沿用原值。
REDIS_PASSWORD=cmdb-redis-AUTO
# 平台读写 Redis 的逻辑库编号。随包 Redis 保留 0；切换编号会读到另一组缓存。
REDIS_DB=0

# —— SonarQube 代码质量检查 ——
# SonarQube 连接自己数据库时使用的主机名。随包部署保留 sonarqube-db，Docker 会解析这个服务名。
SONARQUBE_POSTGRES_HOST=sonarqube-db
# SonarQube 连接 PostgreSQL 的端口。随包数据库监听 5432，默认保留。
SONARQUBE_POSTGRES_PORT=5432
# 保存 SonarQube 项目和分析结果的数据库名称。默认 sonar，升级时沿用。
SONARQUBE_POSTGRES_DB=sonar
# 随包 PostgreSQL 的主版本。一键部署脚本固定写入 15；数据库跨主版本升级需要迁移数据。
SONARQUBE_POSTGRES_MAJOR_VERSION=15
# SonarQube 登录 PostgreSQL 的业务账号。默认 sonar，已有库应与数据库内账号一致。
SONARQUBE_POSTGRES_USER=sonar
# 上述账号的数据库密码。新装可保留 AUTO 标记；升级用已有密码，确保 SonarQube 能读到原来的分析结果。
SONARQUBE_POSTGRES_PASSWORD=cmdb-sonar-AUTO
# SonarQube 数据库文件存放的位置。留空使用数据根目录下的 sonarqube-postgres；迁移已有数据库时填原目录或原命名卷。
SONARQUBE_POSTGRES_DATA_SOURCE=
# 使用 Docker 管理的命名卷时填写卷名。沿用已有卷时须与其名称一致；使用默认宿主机目录时通常无需修改。
SONARQUBE_POSTGRES_VOLUME_NAME=go-cmdb_cmdb-sonarqube-postgres-data
# PostgreSQL 挂载宿主机目录时附加的选项。通常留空；需要 SELinux 私有标签时可填 :Z。命名卷须留空。
SONARQUBE_POSTGRES_VOLUME_SUFFIX=
# PostgreSQL 容器启动时使用的安全选项。默认 seccomp=unconfined，表示不应用 seccomp 系统调用过滤；有容器安全策略时按其配置。
SONARQUBE_POSTGRES_SECURITY_OPT=seccomp=unconfined
# SonarQube 数据和日志目录的 SELinux 挂载标签。默认 Z 表示容器私用标签，此处只填标签字母。
SONARQUBE_VOLUME_SELINUX_LABEL=Z
# 搜索服务需要的宿主机内核参数，限制单个进程最多可用的内存映射区域数。默认 1048576；脚本要求至少 262144。
SONARQUBE_VM_MAX_MAP_COUNT=1048576
# 是否把上面的内核参数保存到系统配置。true 会写入配置文件，便于重启后恢复；false 跳过持久化。
SONARQUBE_SYSCTL_PERSIST=true
# 开启持久化时写入哪个宿主机文件。通常保留默认的 sysctl.d 路径；自定义时填写绝对路径。
SONARQUBE_SYSCTL_FILE=/etc/sysctl.d/99-cmdb-sonarqube.conf
# 是否跳过 SonarQube 内置搜索服务的启动检查。默认 false 会执行检查；正式部署建议保留。
SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=false

# —— 容器网络 ——
# API、Web 和数据库等容器相互通信使用的 Docker 网络名。默认 go-cmdb_cmdb-net，升级时沿用。
CMDB_NETWORK_NAME=go-cmdb_cmdb-net

# —— 初始化数据和管理员 ——
# 是否由启动脚本导入初始化 SQL。true 会在新库导入，已有用户表时通常跳过；自行准备数据库时可设 false。
AUTO_IMPORT_ON_START=true
# 即使已有用户表也重新导入初始化 SQL。默认 false；开启可能覆盖已有业务数据，仅在明确需要重建时使用。
FORCE_IMPORT=false
# 导入初始化 SQL 后是否只保留 admin。true 会删除此次导入的其他用户；若要保留这些用户，首次导入前设为 false。
KEEP_ONLY_ADMIN=true
# 平台网页的初始管理员密码，登录账号为 admin。正式安装前请把默认值改成自己的密码。
ADMIN_PASSWORD=admin
# 初始化 admin 时使用的联系邮箱。可留空；初始化脚本创建该账号时可使用默认占位邮箱。
ADMIN_EMAIL=
# 初始化 admin 时使用的联系电话。无需填写联系方式时留空。
ADMIN_PHONE=
# 导入后校准管理员时是否重设已有 admin 密码。true 使用 ADMIN_PASSWORD；false 保留已有的非空密码。普通升级跳过导入时不会据此重置密码。
RESET_ADMIN_PASSWORD_AFTER_BOOT=true

# —— 登录、凭据和网页远程桌面 ——
# 平台为网页登录令牌签名的密钥。新装可自动生成，升级沿用；更换后原登录令牌将无法通过验证。
JWT_SECRET=cmdb-jwt-AUTO
# 加密平台保存的凭据，例如远程主机的连接密码。新装可自动生成，须与数据库一起备份；直接更换可能导致旧凭据无法解密。
CREDENTIAL_SECRET=cmdb-credential-AUTO
# 平台签发的登录令牌能使用多少分钟。默认 1440，即 24 小时；需要缩短登录有效期时可调小。
JWT_TTL_MINUTES=1440
# 平台和 Windows 网页远程桌面网关共享的认证密钥，用于建立远程连接。新装保留 AUTO 即可；手动设置需 32 个十六进制字符。
BROWSER_RDP_JSON_AUTH_SECRET=AUTO
# Windows 网页远程桌面连接凭证的有效秒数。300 表示 5 分钟，用于远程连接的认证流程。
BROWSER_RDP_SESSION_TTL_SECONDS=300

# —— 主机 Agent ——
# Agent 向平台上报心跳时出示的令牌。新装可自动生成；更改时需同步更新已部署的 Agent。
CMDB_AGENT_HEARTBEAT_TOKEN=cmdb-agent-AUTO
# Agent 每隔多久向平台报告在线状态。30s 表示 30 秒；使用带时间单位的值。
CMDB_AGENT_HEARTBEAT_INTERVAL=30s
# Agent 每隔多久采集一次 CPU、内存等主机指标。15s 表示 15 秒；调小会提高采集频率。
CMDB_AGENT_COLLECT_INTERVAL=15s

# —— 可选 HTTPS ——
# 是否由随包 Web 服务提供 HTTPS。默认注释表示关闭；启用时取消本组四个配置项的注释，填好证书后运行 start.sh。
# HTTPS_ENABLED=true
# 浏览器访问 HTTPS 使用的端口。默认 443；改成 8443 时用 https://域名:8443 访问。须与 HTTP 入口端口不同。
# HTTPS_PORT=443
# 填域名对应的 PEM 完整证书链路径，例如 ./certs/fullchain.pem。相对路径从部署目录算起。
# HTTPS_CERT_FILE=./certs/fullchain.pem
# 填与上述证书配对的无口令 PEM 私钥路径，例如 ./certs/privkey.pem。私钥文件由部署者提供并妥善保管。
# HTTPS_KEY_FILE=./certs/privkey.pem
CMDB_DEFAULT_ENV
}

annotate_env_settings() (
  local tmp
  tmp="$(mktemp "${ENV_FILE}.notes.XXXXXX")"
  trap 'rm -f "${tmp}"' EXIT
  write_default_env | awk '
    function key(line) {
      sub(/^#[[:space:]]*/, "", line)
      if (line !~ /^[A-Z][A-Z0-9_]*=/) return ""
      sub(/=.*/, "", line)
      return line
    }
    NR == FNR { k = key($0); if (k != "") notes[k] = prev; prev = $0; next }
    { k = key($0); if (k in notes && last != notes[k]) print notes[k]; print; last = $0 }
  ' - "${ENV_FILE}" > "${tmp}"
  if ! cmp -s "${tmp}" "${ENV_FILE}"; then
    mv -f "${tmp}" "${ENV_FILE}"
  fi
)

initialize_env_defaults() (
  umask 077
  local template="${BASE_DIR}/.env.example"
  if [[ ! -f "${template}" ]]; then
    template="$(mktemp)"
    trap 'rm -f -- "${template}"' EXIT
    write_default_env > "${template}"
  fi
  initialize_env_from_template "${template}"
)

initialize_env_from_template() (
  local template="$1" input="${ENV_FILE}"
  local key marker suffix tmp target containers volumes
  local keys=(MYSQL_ROOT_PASSWORD MYSQL_PASSWORD REDIS_PASSWORD SONARQUBE_POSTGRES_PASSWORD ADMIN_PASSWORD JWT_SECRET CREDENTIAL_SECRET BROWSER_RDP_JSON_AUTH_SECRET CMDB_AGENT_HEARTBEAT_TOKEN)
  local pending=()
  [[ -f "${input}" ]] || input="${template}"
  source "${input}"
  for key in "${keys[@]}"; do
    if [[ "${key}" == ADMIN_PASSWORD && ( -z "${ADMIN_PASSWORD:-}" || "${ADMIN_PASSWORD}" == cmdb-admin-AUTO ) ]]; then
      pending+=("${key}")
      continue
    fi
    case "${!key:-}" in
      ""|AUTO|*-AUTO)
        # Existing deployments can recover this key from their persisted copy.
        if [[ "${key}" == CREDENTIAL_SECRET && -z "${!key:-}" && ( -s "${CMDB_DATA_DIR:-/data}/.cmdb-credential-secret" || -f "${RUNTIME_CONFIG}" ) ]]; then continue; fi
        if [[ -n "${!key:-}" ]] && ! grep -Fxq "${key}=${!key}" "${template}"; then continue; fi
        pending+=("${key}") ;;
    esac
  done
  [[ "${#pending[@]}" -gt 0 || ! -f "${ENV_FILE}" ]] || return 0
  if [[ -e "${IMPORT_MARKER}" || -f "${RUNTIME_CONFIG}" || -e "${CMDB_DATA_DIR:-/data}/.cmdb-credential-secret" ]] || data_directory_has_content "${CMDB_DATA_DIR:-/data}/mysql"; then
    die "发现已有部署数据，请恢复原 .env 中的密码和密钥。"
  fi
  containers="$(docker ps -a --filter 'name=^/cmdb-mysql$' --format '{{.Names}}')" || die "无法检查已有 MySQL 容器。"
  volumes="$(docker volume ls --format '{{.Name}}')" || die "无法检查已有 MySQL 数据卷。"
  if [[ -n "${containers}" ]] || grep -Fxq "${COMPOSE_PROJECT_NAME:-go-cmdb}_cmdb-mysql-data" <<< "${volumes}"; then
    die "发现已有 MySQL 容器或数据卷，请恢复原 .env。"
  fi
  target="${ENV_FILE}"
  mkdir "${target}.init-lock" || die "另一个进程正在初始化 .env。"
  trap 'rmdir "${target}.init-lock"' EXIT
  if [[ "${input}" != "${target}" && -f "${target}" ]]; then return 0; fi
  tmp="$(mktemp "${target}.new.XXXXXX")"
  trap 'rm -f -- "${tmp}"; rmdir "${target}.init-lock"' EXIT
  cat "${input}" > "${tmp}"
  source "${tmp}"
  ENV_FILE="${tmp}"
  for key in "${pending[@]}"; do
    if [[ "${key}" == ADMIN_PASSWORD ]]; then
      if [[ -z "${ADMIN_PASSWORD:-}" || "${ADMIN_PASSWORD}" == cmdb-admin-AUTO ]]; then
        update_env_value ADMIN_PASSWORD admin
      fi
      continue
    fi
    marker="$(sed -n "s/^${key}=//p" "${template}")"
    [[ "${marker}" == AUTO || "${marker}" == *-AUTO ]] || die "请使用与 start.sh 配套的 .env.example。"
    [[ -z "${!key:-}" || "${!key}" == "${marker}" ]] || continue
    local bytes=32
    [[ "${key}" != BROWSER_RDP_JSON_AUTH_SECRET ]] || bytes=16
    suffix="$(openssl rand -hex "${bytes}")" || die "生成默认密码失败，请检查 openssl。"
    update_env_value "${key}" "${marker%AUTO}${suffix}"
  done
  mv -- "${tmp}" "${target}"
  log "本环境的默认密码和密钥已保存到 .env。"
)

# Resolve the runtime before inspecting containers, volumes, or creating .env.
add_docker_repository() (
  local manager="$1" distro suite base tmp release='$releasever'
  local mirror=https://mirrors.aliyun.com/docker-ce/linux
  [[ -r /etc/os-release ]] || die "无法识别 Linux 发行版以配置 Docker 软件源。"
  . /etc/os-release
  distro="${ID:-}"
  tmp="$(mktemp)"
  trap 'rm -f -- "${tmp}"' EXIT
  case "${manager}:${distro}" in
    apt:ubuntu|apt:debian)
      suite="${VERSION_CODENAME:-}"
      [[ "${suite}" =~ ^[a-z0-9-]+$ ]] || die "无法识别 Docker APT 发行版代号。"
      base="${mirror}/${distro}"
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove ca-certificates curl
      curl -fsSL --retry 3 "${base}/gpg" -o "${tmp}"
      install -d -m 0755 /etc/apt/keyrings
      install -m 0644 "${tmp}" /etc/apt/keyrings/cmdb-docker.asc
      printf 'deb [arch=%s signed-by=/etc/apt/keyrings/cmdb-docker.asc] %s %s stable\n' \
        "$(dpkg --print-architecture)" "${base}" "${suite}" > "${tmp}"
      install -m 0644 "${tmp}" /etc/apt/sources.list.d/cmdb-docker.list
      apt-get update
      ;;
    dnf:*|yum:*)
      case "${distro}" in
        alinux)
          [[ "${VERSION_ID%%.*}" == 3 ]] || die "暂不支持此 Alibaba Cloud Linux 版本自动添加 Docker 软件源。"
          base="${mirror}/centos"
          release=8
          ;;
        centos|fedora|rhel) base="${mirror}/${distro}" ;;
        rocky|almalinux) base="${mirror}/rhel" ;;
        *) die "无法为 ${distro} 自动配置 Docker RPM 软件源。" ;;
      esac
      cat > "${tmp}" <<EOF
[cmdb-docker-ce-stable]
name=CMDB Docker CE (Aliyun)
baseurl=${base}/${release}/\$basearch/stable
enabled=1
gpgcheck=1
gpgkey=${base}/gpg
EOF
      install -m 0644 "${tmp}" /etc/yum.repos.d/cmdb-docker-ce.repo
      ;;
    *) die "无法为 ${distro} 自动配置 Docker 软件源。" ;;
  esac
)

install_docker_packages() {
  local need_engine="$1" manager
  local -a packages=(docker-compose-plugin)
  [[ "$(uname -s)" == Linux && "${EUID}" == 0 ]] || die "缺少 Docker Engine 或 Compose，请先安装，或在 Linux 新主机上使用 root 启动。"
  if [[ "${need_engine}" == true ]]; then
    packages+=(docker-ce docker-ce-cli containerd.io)
  fi

  if command -v apt-get >/dev/null; then
    if ! command -v curl >/dev/null || [[ ! -s /etc/ssl/certs/ca-certificates.crt ]]; then
      apt-get update
    fi
    add_docker_repository apt
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-remove "${packages[@]}" openssl || die "安装 Docker 依赖失败，请检查阿里云软件源与上方 APT 输出。"
  elif command -v dnf >/dev/null || command -v yum >/dev/null; then
    manager=dnf
    command -v dnf >/dev/null || manager=yum
    add_docker_repository "${manager}"
    "${manager}" --disablerepo='docker-ce-*' install -y "${packages[@]}" openssl || die "安装 Docker 依赖失败，请检查阿里云软件源与上方 RPM 输出。"
  else
    die "请先为此系统安装 Docker Engine 和 Compose：https://docs.docker.com/engine/install/"
  fi
}

has_compose() {
  docker compose version >/dev/null 2>&1 || { command -v docker-compose >/dev/null && docker-compose version >/dev/null 2>&1; }
}

if ! command -v docker >/dev/null; then
  log "新装环境缺少 Docker，正在从阿里云 Docker CE 软件源安装 Docker Engine 和 Compose"
  install_docker_packages true
elif ! has_compose; then
  log "正在从阿里云 Docker CE 软件源补装 Docker Compose"
  install_docker_packages false
fi
command -v docker >/dev/null || die "软件包安装后仍找不到 docker，请检查 PATH。"
if ! docker info >/dev/null 2>&1; then
  if [[ "${EUID}" == 0 && -z "${DOCKER_HOST:-}" && -z "${DOCKER_CONTEXT:-}" ]] && command -v systemctl >/dev/null && [[ "$(docker context show 2>/dev/null || echo default)" == default ]]; then
    systemctl start docker || die "Docker 服务启动失败，请查看 journalctl -u docker。"
  fi
  docker info >/dev/null || die "无法连接 Docker 服务，请检查服务状态、Docker 上下文和账号权限。"
fi
if docker compose version >/dev/null 2>&1; then
  COMPOSE_COMMAND=(docker compose)
elif command -v docker-compose >/dev/null 2>&1 && docker-compose version >/dev/null 2>&1; then
  legacy_compose_version="$(docker-compose version --short 2>/dev/null | sed 's/^v//')"
  if [[ "${legacy_compose_version}" =~ ^1\.([0-9]+)\. ]] && (( BASH_REMATCH[1] < 27 )); then
    die "docker-compose 版本过低：${legacy_compose_version}，至少需要 1.27.0。"
  fi
  COMPOSE_COMMAND=(docker-compose)
else
  die "未找到 docker compose 或 docker-compose。"
fi


append_missing_https_examples() {
  local example key added=false
  for example in HTTPS_ENABLED=true HTTPS_PORT=443 HTTPS_CERT_FILE=./certs/fullchain.pem HTTPS_KEY_FILE=./certs/privkey.pem; do
    key="${example%%=*}"
    if grep -Eq "^[[:space:]]*(#[[:space:]]*)?(export[[:space:]]+)?${key}=" "${ENV_FILE}"; then
      continue
    fi
    if [[ "${added}" == false ]]; then
      printf '\n# 可选 HTTPS：取消所需配置的注释，证书路径相对于部署目录。\n' >> "${ENV_FILE}"
      added=true
    fi
    printf '# %s\n' "${example}" >> "${ENV_FILE}"
  done
}

initialize_env_defaults
append_missing_https_examples

# shellcheck disable=SC1090
source "${ENV_FILE}"

for setting in MYSQL_ROOT_PASSWORD MYSQL_PASSWORD REDIS_PASSWORD SONARQUBE_POSTGRES_PASSWORD JWT_SECRET BROWSER_RDP_JSON_AUTH_SECRET CMDB_AGENT_HEARTBEAT_TOKEN; do
  [[ -n "${!setting:-}" ]] || die "请在 .env 中设置 ${setting}。升级时请沿用原值。"
done

[[ "${PULL_BUSINESS_IMAGES:-true}" =~ ^(true|false)$ ]] || die "PULL_BUSINESS_IMAGES 只能是 true 或 false。"
export SONARQUBE_POSTGRES_DATA_SOURCE="${SONARQUBE_POSTGRES_DATA_SOURCE:-${CMDB_DATA_DIR:-/data}/sonarqube-postgres}"
export SONARQUBE_POSTGRES_VOLUME_NAME="${SONARQUBE_POSTGRES_VOLUME_NAME:-go-cmdb_cmdb-sonarqube-postgres-data}"
export SONARQUBE_POSTGRES_VOLUME_SUFFIX="${SONARQUBE_POSTGRES_VOLUME_SUFFIX:-}"
export SONARQUBE_POSTGRES_SECURITY_OPT="${SONARQUBE_POSTGRES_SECURITY_OPT:-seccomp=unconfined}"
[[ "${SONARQUBE_POSTGRES_SECURITY_OPT}" =~ ^(seccomp=|apparmor=)[A-Za-z0-9_.-]+$ ]] || die "SONARQUBE_POSTGRES_SECURITY_OPT 格式不合法，例如 seccomp=unconfined。"
export SONARQUBE_VM_MAX_MAP_COUNT="${SONARQUBE_VM_MAX_MAP_COUNT:-1048576}"
export SONARQUBE_SYSCTL_PERSIST="${SONARQUBE_SYSCTL_PERSIST:-true}"
export SONARQUBE_SYSCTL_FILE="${SONARQUBE_SYSCTL_FILE:-/etc/sysctl.d/99-cmdb-sonarqube.conf}"
[[ "${SONARQUBE_VM_MAX_MAP_COUNT}" =~ ^[0-9]+$ ]] || die "SONARQUBE_VM_MAX_MAP_COUNT 必须是数字。"
(( 10#${SONARQUBE_VM_MAX_MAP_COUNT} >= 262144 )) || die "SONARQUBE_VM_MAX_MAP_COUNT 不能低于 262144。"
[[ "${SONARQUBE_SYSCTL_PERSIST}" =~ ^(true|false)$ ]] || die "SONARQUBE_SYSCTL_PERSIST 只能是 true 或 false。"
[[ "${SONARQUBE_SYSCTL_FILE}" == /* && "${SONARQUBE_SYSCTL_FILE}" != */ ]] || die "SONARQUBE_SYSCTL_FILE 必须是绝对文件路径。"
[[ "${SONARQUBE_POSTGRES_VOLUME_NAME}" =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ ]] || die "SONARQUBE_POSTGRES_VOLUME_NAME 格式不合法。"
case "${SONARQUBE_POSTGRES_DATA_SOURCE}" in
  sonarqube-postgres-data)
    [[ -z "${SONARQUBE_POSTGRES_VOLUME_SUFFIX}" ]] || die "使用 Docker 命名卷时，SONARQUBE_POSTGRES_VOLUME_SUFFIX 必须为空。"
    ;;
  /*)
    [[ "${SONARQUBE_POSTGRES_VOLUME_SUFFIX}" =~ ^(:[A-Za-z0-9,]*)?$ ]] || die "SONARQUBE_POSTGRES_VOLUME_SUFFIX 格式不合法，例如 :Z。"
    ;;
  *)
    die "SONARQUBE_POSTGRES_DATA_SOURCE 只能是 sonarqube-postgres-data 或绝对路径。"
    ;;
esac
CMDB_DATA_DIR="${CMDB_DATA_DIR:-/data}"
CMDB_DATA_DIR="${CMDB_DATA_DIR%/}"
[[ -n "${CMDB_DATA_DIR}" && "${CMDB_DATA_DIR}" == /* && "${CMDB_DATA_DIR}" != "/" ]] || die "CMDB_DATA_DIR 必须是非根目录的绝对路径，例如 /data。"
export CMDB_DATA_DIR
export CMDB_DATA_DIR_MODE="${CMDB_DATA_DIR_MODE:-0777}"
persist_credential_secret

daemon_arch="$(docker info --format '{{.Architecture}}')"
DEPLOY_PLATFORM="$(cmdb_resolve_platform "${REQUESTED_DEPLOY_PLATFORM:-${DEPLOY_PLATFORM:-auto}}" "${daemon_arch}")" || die "无法确定部署架构。"
export DEPLOY_PLATFORM
# The published private MySQL 5.7 tag has AMD64 only. Do not switch to an
# unverified public image while resolving a fixed deployment release.
export MYSQL_PLATFORM=linux/amd64
export CMDB_WIN_PLATFORM="$(cmdb_resolve_platform "${CMDB_WIN_PLATFORM:-auto}" "${DEPLOY_PLATFORM}")" || die "cmdb-win 架构配置无效。"
export CMDB_RUNNER_PLATFORM="$(cmdb_resolve_platform "${CMDB_RUNNER_PLATFORM:-auto}" "${DEPLOY_PLATFORM}")" || die "构建环境架构配置无效。"
for service_platform in "cmdb-win:${CMDB_WIN_PLATFORM}" "cmdb-build:${CMDB_RUNNER_PLATFORM}"; do
  if [[ "${service_platform#*:}" != "${DEPLOY_PLATFORM}" ]]; then
    warn "${service_platform%%:*} 当前使用 ${service_platform#*:}，ARM 主机需要 AMD64 模拟支持；这不是原生 ARM64 镜像。"
  fi
done
if [[ "${MYSQL_PLATFORM}" != "${DEPLOY_PLATFORM}" ]]; then
  warn "MySQL 5.7 保留 ${MYSQL_PLATFORM}；其官方镜像没有 ARM64 版本。原生双架构服务使用 ${DEPLOY_PLATFORM}。"
fi

export DOCKER_DEFAULT_PLATFORM="${DEPLOY_PLATFORM}"
export SERVER_IP="${SERVER_ADDRESS}"
export WEB_PORT="${REQUESTED_WEB_PORT}"
export API_PORT=3000
export MYSQL_PORT=3306
export POSTGRES_PORT=5432
export REDIS_PORT=6379
export VICTORIAMETRICS_PORT=8428
export CMDB_VICTORIALOGS_WRITE_URL="${CMDB_VICTORIALOGS_WRITE_URL-${CMDB_VICTORIALOGS_URL:-http://victorialogs:9428}}"
export CMDB_VICTORIALOGS_URL="${CMDB_VICTORIALOGS_URL:-http://${SERVER_ADDRESS}:9428}"
export SONARQUBE_PORT=9000
export GUACAMOLE_PORT=8099
export BROWSER_RDP_JSON_AUTH_SECRET
[[ "${BROWSER_RDP_JSON_AUTH_SECRET}" =~ ^[0-9A-Fa-f]{32}$ ]] || die "BROWSER_RDP_JSON_AUTH_SECRET 必须是 32 位十六进制字符串。"
cmdb_set_deployment_images "${VERSION}"
export REDIS_PASSWORD
export REDIS_DB="${REDIS_DB:-0}"
export SONARQUBE_PLATFORM="${DEPLOY_PLATFORM}"
export SONARQUBE_POSTGRES_HOST="${SONARQUBE_POSTGRES_HOST:-sonarqube-db}"
export SONARQUBE_POSTGRES_PORT="${SONARQUBE_POSTGRES_PORT:-5432}"
export SONARQUBE_POSTGRES_DB="${SONARQUBE_POSTGRES_DB:-sonar}"
export SONARQUBE_POSTGRES_USER="${SONARQUBE_POSTGRES_USER:-sonar}"
export SONARQUBE_POSTGRES_PASSWORD
export SONARQUBE_POSTGRES_MAJOR_VERSION=15
[[ "${SONARQUBE_POSTGRES_HOST}" =~ ^[A-Za-z0-9._-]+$ ]] || die "SONARQUBE_POSTGRES_HOST 格式无效：${SONARQUBE_POSTGRES_HOST}。"
[[ "${SONARQUBE_POSTGRES_PORT}" =~ ^[0-9]+$ ]] || die "SONARQUBE_POSTGRES_PORT 必须是数字。"
(( 10#${SONARQUBE_POSTGRES_PORT} >= 1 && 10#${SONARQUBE_POSTGRES_PORT} <= 65535 )) || die "SONARQUBE_POSTGRES_PORT 必须在 1-65535 之间。"
[[ "${SONARQUBE_POSTGRES_DB}" =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]] || die "SONARQUBE_POSTGRES_DB 格式无效：${SONARQUBE_POSTGRES_DB}。"
[[ "${SONARQUBE_POSTGRES_USER}" =~ ^[A-Za-z_][A-Za-z0-9_-]*$ ]] || die "SONARQUBE_POSTGRES_USER 格式无效：${SONARQUBE_POSTGRES_USER}。"
[[ "${SONARQUBE_POSTGRES_MAJOR_VERSION}" =~ ^[0-9]+$ ]] || die "SONARQUBE_POSTGRES_MAJOR_VERSION 必须是数字。"
export CMDB_NETWORK_NAME="${CMDB_NETWORK_NAME:-go-cmdb_cmdb-net}"
if [[ "${WEB_PORT}" == "80" ]]; then
  export FRONTEND_ORIGIN="http://${SERVER_ADDRESS}"
else
  export FRONTEND_ORIGIN="http://${SERVER_ADDRESS}:${WEB_PORT}"
fi
export CMDB_AGENT_BASE_URL="http://${SERVER_ADDRESS}:${API_PORT}"
export CMDB_PUBLIC_BASE_URL="${CMDB_AGENT_BASE_URL}"
rdp_origin="http://${SERVER_ADDRESS}:${GUACAMOLE_PORT}"
[[ "${HTTPS_ENABLED:-false}" =~ ^(true|false)$ ]] || die "HTTPS_ENABLED 只能是 true 或 false。"
if [[ "${HTTPS_ENABLED:-false}" == true ]]; then
  validate_https_files
  FRONTEND_ORIGIN="https://${SERVER_ADDRESS}"
  [[ "${HTTPS_PORT}" == 443 ]] || FRONTEND_ORIGIN+=":${HTTPS_PORT}"
  CMDB_PUBLIC_BASE_URL="${FRONTEND_ORIGIN}"
  rdp_origin="${FRONTEND_ORIGIN}"
fi
export CMDB_AGENT_VICTORIAMETRICS_URL="http://${SERVER_ADDRESS}:${VICTORIAMETRICS_PORT}"
export CMDB_AGENT_METRICS_PUSH_URL="${CMDB_AGENT_VICTORIAMETRICS_URL}"

cd "${BASE_DIR}"
verify_deployment_bundle
print_banner
print_configuration

step 1 "更新 .env 文件"
# Keep credential assignments intact, including quotes and special characters.
update_env_value CMDB_API_IMAGE "${CMDB_API_IMAGE}"
update_env_value CMDB_WEB_IMAGE "${CMDB_WEB_IMAGE}"
update_env_value SERVER_IP "${SERVER_IP}"
update_env_value WEB_PORT "${WEB_PORT}"
update_env_value API_PORT "${API_PORT}"
update_env_value REDIS_DB "${REDIS_DB}"
# Do not pin the detected platform in .env: copied deployments must auto-detect again.
update_env_value SONARQUBE_POSTGRES_HOST "${SONARQUBE_POSTGRES_HOST}"
update_env_value SONARQUBE_POSTGRES_PORT "${SONARQUBE_POSTGRES_PORT}"
update_env_value SONARQUBE_POSTGRES_DB "${SONARQUBE_POSTGRES_DB}"
update_env_value SONARQUBE_POSTGRES_USER "${SONARQUBE_POSTGRES_USER}"
update_env_value SONARQUBE_POSTGRES_MAJOR_VERSION "${SONARQUBE_POSTGRES_MAJOR_VERSION}"
update_env_value SONARQUBE_POSTGRES_DATA_SOURCE "${SONARQUBE_POSTGRES_DATA_SOURCE}"
update_env_value SONARQUBE_POSTGRES_VOLUME_NAME "${SONARQUBE_POSTGRES_VOLUME_NAME}"
update_env_value SONARQUBE_POSTGRES_VOLUME_SUFFIX "${SONARQUBE_POSTGRES_VOLUME_SUFFIX}"
update_env_value SONARQUBE_POSTGRES_SECURITY_OPT "${SONARQUBE_POSTGRES_SECURITY_OPT}"
update_env_value SONARQUBE_VM_MAX_MAP_COUNT "${SONARQUBE_VM_MAX_MAP_COUNT}"
update_env_value SONARQUBE_SYSCTL_PERSIST "${SONARQUBE_SYSCTL_PERSIST}"
update_env_value SONARQUBE_SYSCTL_FILE "${SONARQUBE_SYSCTL_FILE}"
update_env_value CMDB_NETWORK_NAME "${CMDB_NETWORK_NAME}"
update_env_value CMDB_DATA_DIR "${CMDB_DATA_DIR}"
update_env_value CMDB_DATA_DIR_MODE "${CMDB_DATA_DIR_MODE}"
update_env_value FRONTEND_ORIGIN "${FRONTEND_ORIGIN}"
update_env_value CMDB_PUBLIC_BASE_URL "${CMDB_PUBLIC_BASE_URL}"
update_env_value CMDB_AGENT_BASE_URL "${CMDB_AGENT_BASE_URL}"
update_env_value CMDB_AGENT_VICTORIAMETRICS_URL "${CMDB_AGENT_VICTORIAMETRICS_URL}"
update_env_value CMDB_AGENT_METRICS_PUSH_URL "${CMDB_AGENT_METRICS_PUSH_URL}"
annotate_env_settings
success ".env 文件已更新"

step 2 "更新 runtime/config.yaml 文件"
generate_runtime_config
compose_cmd config >/dev/null
success "runtime/config.yaml 文件已更新"

step 3 "拉取 API/Web 版本和固定服务镜像"
log "部署平台：${DEPLOY_PLATFORM}"
ensure_image "${CMDB_API_IMAGE}" "${PULL_BUSINESS_IMAGES:-true}"
ensure_image "${CMDB_WEB_IMAGE}" "${PULL_BUSINESS_IMAGES:-true}"
ensure_image "${CMDB_RUNNER_IMAGE}" true "${CMDB_RUNNER_PLATFORM}"
ensure_image "${MYSQL_IMAGE}" true "${MYSQL_PLATFORM}"
ensure_image "${REDIS_IMAGE}" true
ensure_image "${VICTORIAMETRICS_IMAGE}" true
ensure_image "quay.io/victoriametrics/victoria-logs:v1.54.0" true
ensure_image "${SONARQUBE_IMAGE}" true
ensure_image "${SONARQUBE_POSTGRES_IMAGE}" true
ensure_image "${CMDB_WIN_IMAGE}" true "${CMDB_WIN_PLATFORM}"
success "SonarQube 镜像已就绪：${SONARQUBE_IMAGE}"
success "Windows 远程桌面镜像已就绪：${CMDB_WIN_IMAGE}"
success "docker-compose.yml 镜像版本已更新"

step 4 "准备宿主机数据目录"
ensure_sonarqube_vm_max_map_count
ensure_data_directories
migrate_legacy_data
prepare_sonarqube_data
verify_sonarqube_postgres_storage
success "数据将持久化到 ${CMDB_DATA_DIR}"

step 5 "启动或更新服务"
compose_cmd up -d --remove-orphans cmdb-mysql cmdb-redis
log "等待数据库启动..."
wait_for_mysql
import_database
sync_basic_agent_urls
log "启动 SonarQube、监控和 Windows 远程桌面服务"
start_sonarqube_stack
compose_cmd up -d --force-recreate --remove-orphans cmdb-api cmdb-web
log "等待服务启动..."
wait_for_web_api

step 6 "检查服务状态"
check_all_services

print_summary
