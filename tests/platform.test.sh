#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "${ROOT}/docker/platform.sh"
[[ "$(cmdb_resolve_platform auto aarch64)" == linux/arm64 ]]
[[ "$(cmdb_normalize_platform amd)" == linux/amd64 ]]
[[ "$(cmdb_normalize_platform arm)" == linux/arm64 ]]
[[ "$(cmdb_resolve_platform '' x86_64)" == linux/amd64 ]]
[[ "$(cmdb_resolve_platform linux/amd64 aarch64)" == linux/amd64 ]]
[[ "$(cmdb_resolve_platform arm64 x86_64)" == linux/arm64 ]]
if cmdb_resolve_platform auto riscv64 2>/dev/null; then exit 1; fi
if cmdb_resolve_platform linux/386 x86_64 2>/dev/null; then exit 1; fi
DEPLOY_PLATFORM=linux/arm64
TEST_IMAGE=shared:v1
TEST_IMAGE_AMD64=amd:v1
TEST_IMAGE_ARM64=arm:v1
select_arch_image TEST_IMAGE fallback:v1
[[ "$TEST_IMAGE" == arm:v1 ]]
# A legacy AMD64 service on an ARM host must select its AMD64 image override.
select_arch_image TEST_IMAGE fallback:v1 linux/amd64
[[ "$TEST_IMAGE" == amd:v1 ]]
DEPLOY_PLATFORM=linux/amd64
select_arch_image TEST_IMAGE fallback:v1
[[ "$TEST_IMAGE" == amd:v1 ]]
unset TEST_IMAGE TEST_IMAGE_ARM64 TEST_IMAGE_AMD64
select_arch_image TEST_IMAGE fallback:v1
[[ "$TEST_IMAGE" == fallback:v1 ]]
# Buildx must not silently replace a local single-architecture tag with an incomplete index.
if PLATFORM=linux/amd64,linux/arm64 bash "${ROOT}/build/build-images.sh" v1 --skip-npm-install >/dev/null 2>&1; then exit 1; fi
if PLATFORM=linux/amd64,linux/arm64 bash "${ROOT}/build/build-sonarqube-image.sh" >/dev/null 2>&1; then exit 1; fi
if SERVICES=cmdb-win CMDB_WIN_CONTEXT=/nonexistent bash "${ROOT}/build/build-service-images.sh" >/dev/null 2>&1; then exit 1; fi
printf '%s\n' 'platform selection, image overrides, invalid platforms and build guards: PASS'
