# 接入 MasterGo

## 用途

读取设计稿、走查 UI 还原；优先走团队配置好的 MCP 服务

## 申请入口

MasterGo 个人/团队设置中的开放接口令牌；MCP 服务地址由团队提供

## 最小权限

只读设计资源

## AI 对用户的标准话术

> 要使用「MasterGo」能力，需要一次接入：MasterGo 个人/团队设置中的开放接口令牌；MCP 服务地址由团队提供；权限只要只读设计资源就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：MCP 客户端（在 AI 平台侧配置）；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.mastergo-token -w   # MASTERGO_TOKEN：访问令牌（直连 API 时）
security add-generic-password -a "$USER" -s ai-os.mastergo-mcp-url -w   # MASTERGO_MCP_URL：MCP 服务地址（推荐）
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export MASTERGO_TOKEN=...   # 访问令牌（直连 API 时）
export MASTERGO_MCP_URL=...   # MCP 服务地址（推荐）
```

## 验证

```bash
./integrations/mastergo/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
