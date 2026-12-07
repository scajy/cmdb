#!/usr/bin/env python3
"""Check the image choices without pulling images or changing containers/data."""
import json
import os
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[2]
registry = "registry.cn-chengdu.aliyuncs.com/sc_cd/"
fixed = {
    "MYSQL_IMAGE": ("cmdb-mysql", "mysql:5.7"),
    "REDIS_IMAGE": ("cmdb-redis", "redis:7.0-alpine"),
    "SONARQUBE_POSTGRES_IMAGE": ("sonarqube-db", "postgres:15-alpine"),
    "SONARQUBE_IMAGE": ("sonarqube", "cmdb-sonarqube:26.8.0.126808"),
    "VICTORIAMETRICS_IMAGE": ("victoriametrics", "victoria-metrics:v1.156.0"),
    "CMDB_WIN_IMAGE": ("cmdb-win", "cmdb-win:v1.1.0"),
    "CMDB_RUNNER_IMAGE": (None, "cmdb-build:v1.0"),
}
for platform, version in (("linux/amd64", "v9.8.7"), ("linux/arm64", "v2.3.4")):
    env = os.environ.copy()
    env.pop("IMAGE_REGISTRY", None)
    env.update(DEPLOY_PLATFORM=platform, MYSQL_PLATFORM="linux/arm64")
    for variable in fixed:
        for suffix in ("", "_AMD64", "_ARM64"):
            env[variable + suffix] = "old.invalid/stale:latest"
    variables = [*fixed, "CMDB_API_IMAGE", "CMDB_WEB_IMAGE"]
    script = 'source "$1"; cmdb_set_deployment_images "$2"; '
    script += 'printf "%s\\n" ' + " ".join('"${' + name + '}"' for name in variables)
    result = subprocess.check_output(
        ["bash", "-c", script, "test", str(root / "docker/images.sh"), version],
        env=env, text=True,
    )
    lines = result.splitlines()
    assert len(lines) == len(variables)
    images = dict(zip(variables, lines))
    for variable, (_, tag) in fixed.items():
        assert images[variable] == registry + tag, (variable, images[variable])
    assert images["CMDB_API_IMAGE"] == registry + "cmdb-api:" + version
    assert images["CMDB_WEB_IMAGE"] == registry + "cmdb-web:" + version
    # Poison the original image variables again: Compose must itself enforce
    # fixed services even when called directly, without the start.sh exports.
    env.update(CMDB_API_IMAGE=images["CMDB_API_IMAGE"], CMDB_WEB_IMAGE=images["CMDB_WEB_IMAGE"])
    for files in (("docker/docker-compose.yml",), ("docker/docker-compose.yml", "docker/docker-compose.local.override.yml")):
        command = ["docker", "compose", "--env-file", "docker/.env.example"]
        for file in files:
            command += ["-f", file]
        result = subprocess.check_output(command + ["config", "--format", "json"], cwd=root, env=env, text=True)
        services = json.loads(result)["services"]
        assert "prometheus" not in services and "pushgateway" not in services
        for variable, (service, tag) in fixed.items():
            if service:
                assert services[service]["image"] == registry + tag, service
        assert services["cmdb-mysql"]["platform"] == "linux/amd64"
        assert services["cmdb-api"]["image"] == images["CMDB_API_IMAGE"]
        assert services["cmdb-web"]["image"] == images["CMDB_WEB_IMAGE"]
        assert services["cmdb-api"]["environment"]["PIPELINE_RUNNER_IMAGE"] == images["CMDB_RUNNER_IMAGE"]
    print(platform, version, "fixed deployment images and CLI API/Web versions: PASS")
