# 接入 GitHub

## 用途

读写仓库、创建 PR、查 Actions 与 Release

## 申请入口

GitHub → Settings → Developer settings → Personal access tokens（Fine-grained 优先）

## 最小权限

Contents: Read/Write、Pull requests: Read/Write；只读分析用 Read-only

## AI 对用户的标准话术

> 要使用「GitHub」能力，需要一次接入：GitHub → Settings → Developer settings → Personal access tokens（Fine-grained 优先）；权限只要Contents: Read/Write、Pull requests: Read/Write；只读分析用 Read-only就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：gh（GitHub CLI），执行 gh auth login；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.github-token -w   # GITHUB_TOKEN：访问令牌
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export GITHUB_TOKEN=...   # 访问令牌
```

## 验证

```bash
./integrations/github/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
