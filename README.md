# CMDB Docker 部署与使用

## 快速部署

在 Linux 主机上下载并解压完整部署包，进入含 `start.sh` 的目录，执行一条命令。将示例地址替换为用户和 Agent 能访问的服务器 IPv4 或域名。

```bash
sudo bash ./start.sh v2.0.0 192.0.2.10 80
```

脚本会安装缺少的 Docker 或 Compose、生成配置、拉取镜像、初始化新数据库，并等待 Web 首页和 API 健康接口就绪。成功后打开脚本打印的前端地址。首次登录使用 `admin / admin`，登录后修改密码。AMD64 可原生部署；ARM64 需支持运行 AMD64 的 MySQL 5.7 镜像。

## 1. 部署前准备

- Linux 新主机以 root 运行启动脚本时，先检查 Docker Engine、Compose 和服务连接，再初始化 CMDB。缺少 Docker 时，脚本自动配置阿里云 Docker CE 稳定版软件源（`https://mirrors.aliyun.com/docker-ce/linux`），安装 Engine 和 Compose，再继续启动 CMDB。仅缺 Compose 时只补装插件。支持 Ubuntu、Debian、CentOS、RHEL、Fedora、Rocky、AlmaLinux 和 Alibaba Cloud Linux 3，具体版本和架构取决于镜像站提供的软件包。已有 Docker 的部署账号需能运行 Docker 并设置所需的宿主机参数。
- 准备与当前部署包匹配的 API、Web 和配套服务镜像。当前部署包从配置指定的镜像仓库拉取，私有仓库需先登录。
- 确认 Docker 主机架构。脚本自动检测 AMD64 / ARM64，当前 MySQL 5.7 镜像固定为 AMD64，ARM64 主机需能运行该镜像。
- 保留完整部署目录，包括 `start.sh`、`docker-compose.yml`、镜像及架构脚本、采集配置和 `mysql/init/01-cmdb.sql`。全新部署由 start.sh 使用 OpenSSL 生成带默认密码的 .env，部署包需包含 .env.example。
- 准备持久化磁盘。默认数据目录为 `/data`，可在 `.env` 中用 `CMDB_DATA_DIR` 指定非根目录的绝对路径。SonarQube 的 PostgreSQL 建议使用本地 ext4/XFS 存储，升级时沿用原数据目录及 PostgreSQL 主版本。

使用默认配置可直接启动。若要自定义配置，在部署目录执行以下命令后编辑 `.env`。首次启动会用随机串替换模板的 AUTO 标记，例如 MySQL 业务密码形如 `cmdb-mysql-随机串`。旧模板中的空密码项也会在全新环境补齐。

```bash
(umask 077; cp -n .env.example .env)
```

常用部署参数如下。实际 `.env` 由部署环境保管。

| 参数 | 用途 |
| --- | --- |
| `MYSQL_ROOT_PASSWORD`、`MYSQL_DATABASE`、`MYSQL_USER`、`MYSQL_PASSWORD` | MySQL 初始化及 CMDB 数据库连接 |
| `REDIS_PASSWORD`、`SONARQUBE_POSTGRES_PASSWORD` | Redis 与 SonarQube 数据库认证 |
| `ADMIN_PASSWORD` | 默认为 `admin`，可在新装前覆盖，用于启用 `admin` 并设置初始密码 |
| `JWT_SECRET`、`CREDENTIAL_SECRET` | 登录签名和平台凭据加密。升级时沿用原值 |
| `BROWSER_RDP_JSON_AUTH_SECRET` | RDP 网关与 API 共享密钥，使用 32 个十六进制字符 |
| `CMDB_AGENT_HEARTBEAT_TOKEN` | Agent 心跳与采集发现令牌 |
| `CMDB_DATA_DIR` | 数据库、指标、日志、上传文件和 RDP 相关数据的持久化根目录 |
| `AUTO_IMPORT_ON_START`、`FORCE_IMPORT` | 控制初始化 SQL 导入。常规升级保持 `FORCE_IMPORT=false` |

## 2. 启动与验收

在含 `start.sh` 的部署目录执行以下命令。将示例中的镜像标签、主机地址和 Web 端口换成实际部署值。

```bash
./start.sh v2.0.0 192.0.2.10 80 auto
```

依次传入 **API/Web 镜像标签、服务器 IPv4 或域名、Web 端口、部署架构**。架构可选 `auto`、`amd64`、`arm64`。基础服务镜像使用部署包固定版本。脚本生成运行配置、启动容器，并在启用初始化时为新库导入基础数据。已有用户表的数据库默认跳过导入。

```bash
docker compose --env-file .env -f docker-compose.yml ps
curl -fsS http://127.0.0.1:3000/api/v1/health
```

如果自行修改了 Compose 的 API 端口映射，将健康检查命令中的 `3000` 替换为实际端口。健康接口正常后，在浏览器通过部署主机的 Web 端口访问平台。全新环境默认使用账号 `admin`、密码 `admin` 登录；自定义密码时使用 `ADMIN_PASSWORD` 的值，首次登录后修改初始密码。已有环境使用原账号登录。

| 服务 | 默认端口 |
| --- | --- |
| CMDB Web、API | Web 默认 `80`，由启动参数指定。API `3000` |
| MySQL、Redis | `3306`、`6379` |
| VictoriaMetrics、VictoriaLogs | `8428`、`9428` |
| SonarQube、SonarQube PostgreSQL | `9000`、`5432` |
| Windows 浏览器远程桌面网关 | `8099` |

首次部署时，基本设置使用启动参数中的服务器地址，监控端口为 `8428`，日志端口为 `9428`。再次运行启动脚本会保留已保存的地址。基本设置填写远端 Agent 可访问的地址。Docker 中的 API 默认通过 `http://victoriametrics:8428` 查询指标，通过 `http://victorialogs:9428` 写入平台访问日志。使用独立服务时，在 `.env` 中将 `CMDB_VICTORIAMETRICS_QUERY_URL` 和 `CMDB_VICTORIALOGS_WRITE_URL` 分别设为 API 可访问的对应服务地址。将某项显式设为空字符串可让 API 跟随基本设置。独立日志服务也可在首次部署前用 `CMDB_VICTORIALOGS_URL` 同时指定 Agent 和 API 共用的地址。VictoriaLogs 默认监听所有 IPv4 接口，9428 同时提供日志写入和查询，请用安全组限制来源为 CMDB 和采集主机，或用 `VICTORIALOGS_BIND_IP` 绑定可达的内网网卡。已有 Agent 需要重新部署才能更新地址。

数据库、缓存和监控端口按服务间通信及运维访问范围开放。

## 3. 首次使用

1. 在 **组织管理** 建立公司、部门和项目组。在用户与角色管理中配置菜单和操作权限，并按需为用户分配资产访问范围。
2. 在 **系统设置 → 授权管理** 查看许可状态，使用对应安装实例的授权码激活。官方镜像已内置验签公钥，安装时无需配置。原先挂载自定义公钥的部署，升级时请使用内置同一公钥的 API 镜像。模块入口同时受角色权限控制。
3. 在 **凭据中心** 建立主机、云平台、数据库或系统凭据，再添加主机和数据库资产、接入 Kubernetes 集群。资产关联对应凭据用于连接、查询与运维。
4. 按需要接入 CMDB Agent、VictoriaMetrics 或日志后端。先检查一台资产的采集状态，再配置巡检计划、告警规则和通知渠道。
5. 根据场景配置应用、发布流水线和审批流。首次跑发布、云扩容或证书部署时，在测试环境验证连接、权限及执行结果。

[平台功能与项目展示](CMDB-PLATFORM-REPORT.md)

## 4. 升级、停止和备份

**升级**前备份 MySQL、持久化数据（包括另外配置的卷）及加密密钥。保留服务器的 `.env` 和 `CMDB_DATA_DIR` 下的 `.cmdb-credential-secret`，逐项合并新版本新增参数。同步同一版本的 Compose、启动脚本和辅助配置，确认 `FORCE_IMPORT=false`，再用目标镜像标签运行启动命令。升级后检查健康接口并验证实际使用的业务模块。

如果通过 Git 更新旧检出，更新前把旧 `docker/.env` 和直接启动后端使用的 `backend/config.yaml` 备份到仓库目录外。更新后如原文件被 Git 删除，将备份恢复到原路径，再启动服务。保留旧配置中已有的密码、密钥和数据目录。

**停止**保留持久化数据。建议从 `docker/` 使用 Compose 停止部署包内的全部服务。

```bash
docker compose --env-file .env -f docker-compose.yml stop
```

**卸载**可使用 `./clean.sh`，按提示移除本部署的容器、网络和镜像。默认保留持久化数据。`--purge-data` 会删除配置的数据目录及 Compose 卷，仅用于已备份并确认彻底卸载的环境。

## 5. 常见问题

| 现象 | 如何处理 |
| --- | --- |
| 镜像拉取失败或架构不匹配 | 检查仓库登录、目标标签、镜像架构及 ARM 上的 AMD64 兼容运行环境。 |
| 平台打不开 | 检查 Web 端口、防火墙及 API 健康接口。查看 `docker logs --tail 100 cmdb-api` 和 `docker logs --tail 100 cmdb-web`。 |
| MySQL 初始化或连接失败 | 查看 `docker logs --tail 100 cmdb-mysql`，核对库名、账户、密码、地址和数据目录权限。已有库使用正常升级流程。 |
| SonarQube 没有启动 | 先看 `docker logs --tail 100 cmdb-sonarqube-db`。检查 PostgreSQL 数据目录权限、文件系统和主版本，再检查 SonarQube 宿主机参数。 |
| Agent 无数据、日志查不到 | 检查对应采集模式、网络连通性和后端服务地址。日志集群按实际协议填写 HTTP 或 HTTPS。 |
| 新功能入口未显示 | 检查角色权限、系统授权、前后端镜像版本，确认后端已完成菜单初始化后刷新页面。 |
| 初始化 SQL 需要重新生成 | 从干净的初始化库导出。脚本保留默认 `admin`、全部角色、权限、菜单、告警规则模板以及告警触发和恢复通知模板，模板绑定的渠道需在新环境配置并启用。完整源码仓库中使用 `build/export-init-sql.sh` 导出。 |

新部署首次启动后，在「通知管理 → 渠道配置」填写飞书或企业微信的群机器人 Webhook 并保存。首次填写会选中启用，内置 API 和证书监控使用已启用渠道的默认触发、恢复模板。飞书机器人开启签名校验时，还需填写对应的签名密钥。
