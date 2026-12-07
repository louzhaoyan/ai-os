# 接入 阿里云日志服务 SLS

## 用途

按用户/时间窗检索日志，支撑线上问题排查

## 申请入口

阿里云 RAM → 用户 → 创建 AccessKey；附加 AliyunLogReadOnlyAccess

## 最小权限

AliyunLogReadOnlyAccess（只读），禁止主账号 AK

## AI 对用户的标准话术

> 要使用「阿里云日志服务 SLS」能力，需要一次接入：阿里云 RAM → 用户 → 创建 AccessKey；附加 AliyunLogReadOnlyAccess；权限只要AliyunLogReadOnlyAccess（只读），禁止主账号 AK就够。推荐用 CLI 登录，或你自己在终端把凭证存进系统钥匙串，不用把明文发给我。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：aliyun-cli，执行 aliyun configure（推荐，凭证由 CLI 自己管理）；
2. macOS 钥匙串（服务名与自检脚本一致，可直接逐条复制执行，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.aliyun-sls-access-key-id -w   # ALIBABA_CLOUD_ACCESS_KEY_ID：AK ID
security add-generic-password -a "$USER" -s ai-os.aliyun-sls-access-key-secret -w   # ALIBABA_CLOUD_ACCESS_KEY_SECRET：AK Secret
security add-generic-password -a "$USER" -s ai-os.aliyun-sls-region -w   # ALIBABA_CLOUD_REGION：地域，如 cn-hangzhou
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export ALIBABA_CLOUD_ACCESS_KEY_ID=...   # AK ID
export ALIBABA_CLOUD_ACCESS_KEY_SECRET=...   # AK Secret
export ALIBABA_CLOUD_REGION=...   # 地域，如 cn-hangzhou
```

## 验证

```bash
./integrations/aliyun-sls/check.sh
```

0=就绪；2=缺凭证/凭证失效；3=缺 CLI；4=网络或权限失败（不要当成"没配置"忽略）。

## 红线

- 默认只读；写权限单独申请、单独说明；
- 令牌不进仓库、不进聊天记录、不进任务书；建议 90 天轮换。
