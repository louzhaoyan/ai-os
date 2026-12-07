# 接入 Jira

## 用途

查询/创建 Issue、流转状态、查发布版本

## 申请入口

Atlassian Account → Account settings → Security → Create and manage API tokens

## 最小权限

Browse 只读；创建/转态需对应项目写权限

## AI 对用户的标准话术

> 要使用「Jira」能力，需要一次接入：Atlassian Account → Account settings → Security → Create and manage API tokens；权限只要Browse 只读；创建/转态需对应项目写权限就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：无强制 CLI，REST + Basic Auth；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.jira-url -w   # JIRA_URL：站点地址，如 https://yourorg.atlassian.net
security add-generic-password -a "$USER" -s ai-os.jira-email -w   # JIRA_EMAIL：登录邮箱
security add-generic-password -a "$USER" -s ai-os.jira-api-token -w   # JIRA_API_TOKEN：API Token
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export JIRA_URL=...   # 站点地址，如 https://yourorg.atlassian.net
export JIRA_EMAIL=...   # 登录邮箱
export JIRA_API_TOKEN=...   # API Token
```

## 验证

```bash
./integrations/jira/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
