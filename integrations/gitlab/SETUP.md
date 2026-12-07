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
