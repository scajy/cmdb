#!/usr/bin/env bash
# Resolve only MySQL 5.7. Never replace it with MySQL 8 or MariaDB automatically.
cmdb_select_mysql() {
  local requested="${MYSQL_PLATFORM:-auto}" candidate output actual
  MYSQL_PLATFORM="$(cmdb_resolve_platform "$requested" "$DEPLOY_PLATFORM")" || return 1
  [[ "$MYSQL_PLATFORM" == linux/arm64 ]] || return 0
  # An explicitly supplied compatible native image is checked by ensure_image later.
  [[ -z "${MYSQL_IMAGE_ARM64:-}" ]] || return 0
  [[ "${MYSQL_ARM64_PROBE_OFFICIAL:-true}" == true ]] || { MYSQL_PLATFORM=linux/amd64; return 0; }
  # Both are maintained by Docker/MySQL upstream. No community substitution.
  for candidate in mysql:5.7 mysql/mysql-server:5.7; do
    printf '检查官方 MySQL 5.7 ARM64 镜像：%s\n' "$candidate" >&2
    output="$(mktemp)" || return 1
    if docker pull --platform linux/arm64 "$candidate" >"$output" 2>&1; then
      rm -f "$output"
      actual="$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$candidate")" || return 1
      [[ "$actual" == linux/arm64 ]] || { printf '官方镜像平台校验失败：%s\n' "$candidate" >&2; return 1; }
      MYSQL_IMAGE_ARM64="$candidate"
      export MYSQL_IMAGE_ARM64
      printf '使用官方 ARM64 镜像：%s\n' "$candidate" >&2
      return 0
    fi
    if grep -Eqi 'no matching manifest|no match for platform|manifest unknown|manifest.*not found' "$output"; then
      rm -f "$output"
      continue
    fi
    rm -f "$output"
    printf '无法核实 %s 的 ARM64 版本（网络或访问失败）；未修改数据库，也未替换数据库版本。\n' "$candidate" >&2
    return 1
  done
  MYSQL_PLATFORM=linux/amd64
  printf '%s\n' '官方 MySQL 5.7 镜像没有可拉取的 ARM64 版本，使用原 AMD64 镜像；ARM 主机需要模拟支持。' >&2
}
