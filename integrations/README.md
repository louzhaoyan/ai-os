# integrations（外部工具接入包）

每个外部工具一个文件夹，包含三件套：

| 文件 | 作用 |
|---|---|
| `manifest.yaml` | 工具名、能力、CLI / 凭证类型、最小权限、检测方式 |
| `SETUP.md` | 申请入口、最小权限、AI 引导话术、落盘命令 |
| `check.sh` | 只读自检：0=就绪，2=缺凭证/失效/违反只读，3=缺 CLI（可忽略），4=网络/权限失败（不可忽略）；禁止写操作 |

## 接入总表（20 个）

**多 AI / 调度**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `acp-axontag` | 飞书 AI 在本机执行任务、调度多个编码引擎 | 浏览器授权 + launchd 常驻 |

**代码托管**（按所用平台三选一）
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `gitlab` | 仓库/MR/流水线（自建或 GitLab.com） | OAuth / glab / Personal Token |
| `github` | 仓库/PR/Actions | gh login / PAT |
| `gitee` | 仓库/PR | 私人令牌 |

**日志与缺陷（bug 包）**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `tencent-cls` | 腾讯云日志检索 | tccli 登录，只读策略 |
| `aliyun-sls` | 阿里云日志检索 | aliyun-cli，只读策略 |
| `sentry` | 错误事件与堆栈 | Auth Token |
| `tapd` | 缺陷/需求 OpenAPI | API 账号 + 口令（Basic） |
| `jira` | Issue/状态 | 邮箱 + API Token |

**对象存储（storage 包，默认只读）**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `aws-s3` | 亚马逊云 S3 存储桶只读列举与读取 | aws configure / 钥匙串 / 环境变量 |
| `aliyun-oss` | 阿里云 OSS 存储桶只读列举与读取 | aliyun configure / 钥匙串 / 环境变量 |
| `tencent-cos` | 腾讯云 COS 存储桶只读列举与读取 | coscli config init |

**接口（api 包）**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `apifox` | OpenAPI、用例运行 | apifox-cli / 访问令牌 |
| `postman` | Newman 集合回归 | API Key（本地集合可免） |

**数据库（database 包，默认只读）**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `mysql-readonly` | MySQL 只读查询并校验无写权限 | ~/.my.cnf / 环境变量 |
| `postgres-readonly` | PostgreSQL 只读查询并校验无写权限 | ~/.pgpass / 环境变量 |

**设计与原型**
| 接入 | 用途 | 凭证方式 |
|---|---|---|
| `figma` | 设计稿节点/标注读取 | Personal Access Token |
| `mastergo` | 设计稿走查 | 团队 MCP（推荐）/ 令牌 |
| `modao` | 墨刀原型 | 分享链接 + 浏览器，无密钥 |
| `axure` | Axure 原型 | 分享链接 + 浏览器，无密钥 |

## 规则

- 接入包只描述"如何接入与检测"，绝不内嵌任何令牌；
- 默认申请只读权限；写权限必须在 SETUP.md 单列风险；
- 检测脚本可被 `scripts/doctor.sh` 批量调用，也可独立执行；
- 每个凭证的钥匙串服务名在 manifest、SETUP、check.sh 三处必须完全一致（命名 ai-os.&lt;集成&gt;-&lt;凭证&gt;）；
- 平台无个人 API（墨刀、Axure）时如实写"通过分享链接/浏览器接入"，不伪造检测接口。
- 从零搭建「连接器 + 多引擎」的完整步骤（含实测命令与引擎速查）见 [../playbooks/acp-multi-ai-setup-for-others.md](../playbooks/acp-multi-ai-setup-for-others.md)。
