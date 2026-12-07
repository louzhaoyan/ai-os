# 接入 TAPD

## 用途

查询/创建缺陷与需求、同步测试状态（OpenAPI）

## 申请入口

公司 TAPD 管理后台 → API 应用/开放接口，获取 API 用户与口令

## 最小权限

按公司开放平台授权，默认只读；写缺陷单独申请

## AI 对用户的标准话术

> 要使用「TAPD」能力，需要一次接入：公司 TAPD 管理后台 → API 应用/开放接口，获取 API 用户与口令；权限只要按公司开放平台授权，默认只读；写缺陷单独申请就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：无官方 CLI，Basic Auth 调 OpenAPI；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.tapd-api-user -w   # TAPD_API_USER：API 账号
security add-generic-password -a "$USER" -s ai-os.tapd-api-token -w   # TAPD_API_TOKEN：API 口令
security add-generic-password -a "$USER" -s ai-os.tapd-workspace-id -w   # TAPD_WORKSPACE_ID：公司/项目空间 ID
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export TAPD_API_USER=...   # API 账号
export TAPD_API_TOKEN=...   # API 口令
export TAPD_WORKSPACE_ID=...   # 公司/项目空间 ID
```

## 验证

```bash
./integrations/tapd/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
