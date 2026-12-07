# 接入 Gitee（码云）

## 用途

读写仓库、创建 Pull Request、查提交与流水线

## 申请入口

Gitee → 设置 → 私人令牌

## 最小权限

projects、pull_requests 按需；只读用 projects 只读

## AI 对用户的标准话术

> 要使用「Gitee（码云）」能力，需要一次接入：Gitee → 设置 → 私人令牌；权限只要projects、pull_requests 按需；只读用 projects 只读就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：git（HTTPS 带令牌）；无强制 CLI；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.gitee-token -w   # GITEE_TOKEN：私人令牌
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export GITEE_TOKEN=...   # 私人令牌
```

## 验证

```bash
./integrations/gitee/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
