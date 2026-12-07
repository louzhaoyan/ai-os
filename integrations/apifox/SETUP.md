# 接入 Apifox

## 用途

读取 OpenAPI 定义、运行接口用例/测试场景、接口联调

## 申请入口

Apifox → 账号设置 → 开放平台/API 访问令牌；或直接用 apifox-cli 跑用例

## 最小权限

按项目授权只读；CLI 运行用例不需要个人令牌

## AI 对用户的标准话术

> 要使用「Apifox」能力，需要一次接入：Apifox → 账号设置 → 开放平台/API 访问令牌；或直接用 apifox-cli 跑用例；权限只要按项目授权只读；CLI 运行用例不需要个人令牌就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：apifox-cli（npm：apifox-cli）；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.apifox-access-token -w   # APIFOX_ACCESS_TOKEN：访问令牌
security add-generic-password -a "$USER" -s ai-os.apifox-project-id -w   # APIFOX_PROJECT_ID：项目 ID
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export APIFOX_ACCESS_TOKEN=...   # 访问令牌
export APIFOX_PROJECT_ID=...   # 项目 ID
```

## 验证

```bash
./integrations/apifox/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
