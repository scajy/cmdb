#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/docker/platform.sh"
source "$ROOT/docker/mysql-platform.sh"
docker() {
  if [[ "$1" == image ]]; then printf '%s\n' linux/arm64; return 0; fi
  local image="${@: -1}"
  case "$TEST_CASE" in
    unavailable) printf '%s\n' 'no matching manifest for linux/arm64'; return 1 ;;
    oracle) if [[ "$image" == mysql/mysql-server:5.7 ]]; then return 0; fi; printf '%s\n' 'no matching manifest'; return 1 ;;
    network) printf '%s\n' 'TLS handshake timeout'; return 1 ;;
    *) printf '%s\n' 'unexpected Docker call' >&2; return 1 ;;
  esac
}
DEPLOY_PLATFORM=linux/arm64
MYSQL_PLATFORM=auto TEST_CASE=unavailable
cmdb_select_mysql >/dev/null 2>&1
[[ "$MYSQL_PLATFORM" == linux/amd64 ]]
MYSQL_PLATFORM=auto TEST_CASE=oracle
cmdb_select_mysql >/dev/null 2>&1
[[ "$MYSQL_PLATFORM" == linux/arm64 && "$MYSQL_IMAGE_ARM64" == mysql/mysql-server:5.7 ]]
unset MYSQL_IMAGE_ARM64
MYSQL_PLATFORM=auto TEST_CASE=network
if cmdb_select_mysql >/dev/null 2>&1; then printf 'network failure must not be mistaken for missing ARM support\n' >&2; exit 1; fi
MYSQL_PLATFORM=auto MYSQL_IMAGE_ARM64=custom/mysql:5.7-arm64 TEST_CASE=no_call
cmdb_select_mysql
[[ "$MYSQL_PLATFORM" == linux/arm64 ]]
MYSQL_PLATFORM=linux/amd64 TEST_CASE=no_call
cmdb_select_mysql
[[ "$MYSQL_PLATFORM" == linux/amd64 ]]
printf '%s\n' 'MySQL official probe, fallback, explicit override and network error handling: PASS'
