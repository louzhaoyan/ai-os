# 接入 Sentry

## 用途

查询错误事件、堆栈、发布与告警状态

## 申请入口

Sentry → Settings → Auth Tokens（自托管在你的 Sentry 域名下）

## 最小权限

event:read、project:read、org:read

## AI 对用户的标准话术

> 要使用「Sentry」能力，需要一次接入：Sentry → Settings → Auth Tokens（自托管在你的 Sentry 域名下）；权限只要event:read、project:read、org:read就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：无强制 CLI；可选 sentry-cli；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.sentry-auth-token -w   # SENTRY_AUTH_TOKEN：Auth Token
security add-generic-password -a "$USER" -s ai-os.sentry-org -w   # SENTRY_ORG：组织 slug
security add-generic-password -a "$USER" -s ai-os.sentry-url -w   # SENTRY_URL：自托管地址，SaaS 留空
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export SENTRY_AUTH_TOKEN=...   # Auth Token
export SENTRY_ORG=...   # 组织 slug
export SENTRY_URL=...   # 自托管地址，SaaS 留空
```

## 验证

```bash
./integrations/sentry/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
