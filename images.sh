#!/usr/bin/env bash
# Deployed service versions are fixed to the images published to the private
# registry. Old .env entries and architecture-specific image overrides must not
# silently select a different service image. Only API/Web use the CLI version.
cmdb_set_deployment_images() {
  local version="$1"
  export CMDB_API_IMAGE="${IMAGE_REGISTRY:-registry.cn-chengdu.aliyuncs.com/sc_cd}/cmdb-api:${version}"
  export CMDB_WEB_IMAGE="${IMAGE_REGISTRY:-registry.cn-chengdu.aliyuncs.com/sc_cd}/cmdb-web:${version}"
  export MYSQL_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/mysql:5.7
  export REDIS_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/redis:7.0-alpine
  export SONARQUBE_POSTGRES_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/postgres:15-alpine
  export SONARQUBE_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/cmdb-sonarqube:26.8.0.126808
  export VICTORIAMETRICS_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/victoria-metrics:v1.156.0
  export CMDB_WIN_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/cmdb-win:v1.1.0
  export CMDB_RUNNER_IMAGE=registry.cn-chengdu.aliyuncs.com/sc_cd/cmdb-build:v1.0
}
