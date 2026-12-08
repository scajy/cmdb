# CMDB 运维管理平台

通过浏览器管理主机、打开远程终端和传输文件。管理员可以从审计记录查到谁连接了哪台主机、使用了哪个远程账号，以及上传或下载了哪些文件。

[功能清单](#功能清单) · [界面展示](#界面展示) · [在线演示](#在线演示) · [一键部署](#一键部署)

## 功能清单

| 模块 | 支持的功能 |
| --- | --- |
| 主机管理 | 云主机、物理机、虚拟机统一建档，按项目、机房和 IP 筛选，查看 CPU、内存、磁盘、进程与端口。 |
| 远程连接 | 在浏览器工作台按组织和项目选择已授权资产，使用绑定的凭据打开 Linux SSH 或 Windows RDP 会话。 |
| 文件上传与下载 | 浏览远端目录，上传单个文件或整个文件夹，下载远端文件；查看实时进度，上传中断后可从断点继续。 |
| 操作审计 | 按用户、主机和来源 IP 追溯平台操作、远程连接和文件传输；会话有录制时可回放，文件记录可核对路径、大小与结果。 |
| 资产台账与权限 | 登记资产分类、归属、领用和生命周期；通过角色分配功能权限，并控制资产访问范围。 |
| 监控告警与日志 | 监控主机、API 和证书；为告警触发和恢复分别配置通知模板，检索日志，并按计划生成主机巡检报告。 |
| Kubernetes 与云资源 | 查看集群工作负载和 Pod 副本，配置 HPA；支持阿里云 ECS 扩容策略及按账户查看云账单。 |
| 数据库运维 | 维护数据库实例、连接信息和负责人，支持 SQL 查询、审核与慢日志分析。 |
| 工单与应用发布 | 提交和审批运维工单，配置发布流水线，查看执行记录和回滚记录。 |

## 界面展示

以下为平台完整界面，使用示例数据的页面用于展示布局和操作入口。

### 主机管理

**云主机列表**

![云主机列表全屏截图](images/cloud-hosts.png)

### 远程连接

**远程工作台与资产树**

![远程工作台与资产树全屏截图](images/remote.png)

### 文件上传与下载

**文件管理、传输队列与断点续传**

![文件管理、传输队列与断点续传全屏截图](images/files.png)

### 操作审计

**平台操作日志**

![平台操作日志全屏截图](images/operations.png)

**远程会话审计**

![远程会话审计全屏截图](images/sessions.png)

**文件操作审计**

![文件操作审计全屏截图](images/file-audit.png)

### 资产台账与权限

**资产台账**

![资产台账全屏截图](images/ledger.png)

**角色与权限分配入口**

![角色与权限分配入口全屏截图](images/roles.png)

### 监控告警与日志

**告警策略**

![告警策略全屏截图](images/alert-policies.png)

**告警触发与恢复通知模板**

![告警触发与恢复通知模板全屏截图](images/notification-templates.png)

**日志检索**

![日志检索全屏截图](images/log-search.png)

**主机巡检计划**

![主机巡检计划全屏截图](images/inspection.png)

### Kubernetes 与云资源

**Kubernetes 工作负载**

![Kubernetes 工作负载全屏截图](images/kubernetes.png)

**云主机自动扩容**

![云主机自动扩容全屏截图](images/scaling.png)

**云账单**

![云账单全屏截图](images/billing.png)

### 数据库运维

**数据库资产**

![数据库资产全屏截图](images/database.png)

**SQL 审核工单**

![SQL 审核工单全屏截图](images/sql-review.png)

### 工单与应用发布

**我的工单**

![我的工单全屏截图](images/workorders.png)

**发布流水线**

![发布流水线全屏截图](images/pipelines.png)

## 在线演示

| 登录地址 | 演示账号 | 密码 |
| --- | --- | --- |
| [打开演示站登录页](https://demo.scajy.cn/login) | `test` | `DemoTest#2026` |

使用演示账号可只读浏览示例数据。自行部署时，首次安装仅创建超级管理员 `admin`，初始密码由部署目录下的 `.env` 中的 `ADMIN_PASSWORD` 指定。

## 一键部署

在 Linux 服务器解压部署包，进入含 `start.sh` 的目录并执行：

```bash
sudo bash ./start.sh v2.0.0 192.0.2.10 80
```

将 `192.0.2.10` 换成用户和 Agent 能访问的服务器 IP 或域名，`80` 为 Web 端口。发布包解压后即可编辑部署目录的 `.env`。使用默认 HTTP 时直接运行命令，首次启动会生成本机专用的服务密码和密钥。脚本准备 Docker 和 Compose、拉取镜像并初始化新库。启动成功后访问终端打印的 Web 地址。私有镜像仓库需要先登录；ARM64 主机需要能运行 AMD64 的 MySQL 5.7 镜像。

## 自建环境配置、健康检查与升级

### 首次配置

| 需要做什么 | 在哪里配置 |
| --- | --- |
| 自定义初始管理员密码或数据目录 | 仅在需要自定义时，首次启动前在部署目录的 `.env` 中设置 `ADMIN_PASSWORD` 或 `CMDB_DATA_DIR`（默认 `/data`）。 |
| 激活扩展模块 | 在「系统设置 → 授权管理」填写当前实例的授权码，并为用户分配角色权限。 |
| 接收告警 | 在「通知管理 → 渠道配置」填写并启用飞书或企业微信机器人 Webhook。飞书开启签名校验时还需填写签名密钥。 |
| 接入 Agent | 在「基本设置」填写 Agent 可达的监控和日志地址。修改后重新部署已有 Agent。Docker 内的 API 默认通过服务名访问 VictoriaMetrics 和 VictoriaLogs。独立部署时，在 `.env` 设置 `CMDB_VICTORIAMETRICS_QUERY_URL` 和 `CMDB_VICTORIALOGS_WRITE_URL`。 |

### 检查、停止与升级

```bash
docker compose --env-file .env ps
curl -fsS http://127.0.0.1:3000/api/v1/health
docker logs --tail 100 cmdb-api
```

停止服务并保留数据，执行 `docker compose --env-file .env stop`。

升级前备份数据库、持久化数据和 `.env`，保留原密码、密钥以及数据目录中的 `.cmdb-credential-secret`。将发布包解压到已有部署目录时，使用 `tar --exclude=.env -xzf cmdb-docker.tar.gz` 保留原配置。更新部署文件后，保持 `FORCE_IMPORT=false`，将安装命令中的版本换成目标镜像标签再运行。曾挂载自定义授权公钥的实例，升级时需选用内置同一公钥的 API 镜像。

### 使用 HTTPS 域名部署

把域名解析到部署服务器。首次安装直接编辑发布包内的 `.env`。将域名对应的 PEM 完整证书链和无口令私钥放在部署目录的 `certs/` 下，取消以下配置的注释：

```dotenv
HTTPS_ENABLED=true
HTTPS_PORT=443
HTTPS_CERT_FILE=./certs/fullchain.pem
HTTPS_KEY_FILE=./certs/privkey.pem
```

运行 `./start.sh v2.0.0 cmdb.example.com 80`（替换版本和域名）。第三个参数是 HTTP 端口。启用后，该端口会跳转到 HTTPS；网页终端和 Windows 远程桌面通过同一域名访问。升级已有站点时，请在「基本设置」核对「当前站点 URL」。替换证书和私钥后，运行 `./start.sh reload-cert`。脚本校验证书与私钥，热重载 Nginx；挂载仍指向旧文件时仅重建 Web 容器，并核对 HTTPS 入口的证书指纹。保持这四行注释即可使用默认 HTTP。
