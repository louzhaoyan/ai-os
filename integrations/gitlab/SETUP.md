# 接入 GitLab

## 什么时候需要

代码相关技能（coding 场景包）要拉取仓库、推送分支或创建 MR 时。

## 申请入口

1. 登录公司 GitLab（或 GitLab.com）→ 头像 → **Edit profile → Access Tokens**；
2. 勾选最小权限：默认只勾 `read_api` + `read_repository`；需要 AI 自动开 MR 时才加 `api`、`write_repository`；
3. 设置过期时间（建议 90 天），到期轮换。

## AI 对用户的标准话术

> 要使用代码仓库能力，需要一个 GitLab 访问令牌。申请入口在「头像 → Edit profile → Access Tokens」，默认只读权限就够；如果需要我帮你自动创建合并请求，再勾选 api 和 write_repository。令牌只在你本机使用，建议你自己执行下面的命令存进系统钥匙串，我不接触明文。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：`glab auth login --hostname <gitlab-host>`；
2. macOS 钥匙串：

```bash
security add-generic-password -a "$USER" -s ai-os.gitlab-token -w
# 粘贴令牌后回车；自建实例再存 base_url
security add-generic-password -a "$USER" -s ai-os.gitlab-url -w
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：`export GITLAB_TOKEN=...`

## 验证

```bash
./integrations/gitlab/check.sh
```

期望输出 `GITLAB 就绪 (<host>)`，退出码 0。

## 常见故障

| 自检输出 | 退出码 | 含义 | 处理 |
|---|---|---|---|
| `GITLAB 未配置令牌` | 2 | 环境变量和钥匙串都没取到令牌 | 确认钥匙串服务名就是 `ai-os.gitlab-token`（脚本只认这一条 + `GITLAB_TOKEN`，**不读 `glab` 自己的配置**）；用 glab 登录的话要额外 `export GITLAB_TOKEN=<令牌>` 或补存钥匙串 |
| `令牌无效或过期（HTTP 401）` | 2 | 令牌被吊销/过期，或复制时带了空白 | 重新生成，粘贴时去掉首尾空白；过期日建议 90 天并提前轮换 |
| `检测失败（HTTP 403）` | 4 | 令牌有效但 scope 不够 | `read_api` 是调 `/api/v4/user` 的最低要求；只勾了 `read_repository` 会 403 |
| `检测失败（HTTP 404）` | 4 | `ai-os.gitlab-url` 不是 GitLab API 根地址 | 自建实例写站点根（如 `https://gitlab.example.com`），不要写 `/api/v4`、不要带项目路径 |
| `检测失败（HTTP 000）` | 4 | 网络不通 / 需要公司网络或 VPN | 先 `curl -sI <host>` 确认可达，再重跑自检 |

补充：脚本在 `ai-os.gitlab-url` 缺省时回落到 `https://gitlab.com`；公司自建实例一定要存这条，否则会拿内网令牌去打公网地址，表现为 401。
