#!/usr/bin/env bash
# Shared by build and deployment scripts. No Docker operations when sourced.
cmdb_normalize_platform() {
  case "$1" in
    amd|amd64|x86_64|linux/amd64) printf '%s' linux/amd64 ;;
    arm|arm64|aarch64|linux/arm64|linux/arm64/v8) printf '%s' linux/arm64 ;;
    *) printf '不支持的平台：%s（仅支持 linux/amd64、linux/arm64）\n' "$1" >&2; return 1 ;;
  esac
}
cmdb_resolve_platform() {
  if [[ -z "$1" || "$1" == auto ]]; then
    cmdb_normalize_platform "$2"
  else
    cmdb_normalize_platform "$1"
  fi
}

# Optional architecture-specific image overrides. Defaults use one multi-platform tag.
select_arch_image() {
  local variable="$1" fallback="$2" override
  case "${3:-${DEPLOY_PLATFORM}}" in
    linux/amd64) override="${variable}_AMD64" ;;
    linux/arm64) override="${variable}_ARM64" ;;
  esac
  printf -v "${variable}" '%s' "${!override:-${!variable:-${fallback}}}"
  export "${variable}"
}

