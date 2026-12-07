# 接入 Postman

## 用途

用 Newman 跑集合回归、读取 API 资源

## 申请入口

Postman → Settings → API Keys

## 最小权限

只读 Key 用于拉取集合；newman 跑本地集合不需要 Key

## AI 对用户的标准话术

> 要使用「Postman」能力，需要一次接入：Postman → Settings → API Keys；权限只要只读 Key 用于拉取集合；newman 跑本地集合不需要 Key就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：newman（npm：newman）；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.postman-api-key -w   # POSTMAN_API_KEY：API Key
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export POSTMAN_API_KEY=...   # API Key
```

## 验证

```bash
./integrations/postman/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
