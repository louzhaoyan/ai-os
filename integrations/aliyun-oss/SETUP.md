# 接入阿里云 OSS 对象存储

## 用途

列出账号下的存储桶，并只读查看桶内对象。阿里云日志服务 SLS 仍是单独的接入包，这里只补存储桶。

## 申请入口

阿里云 RAM → 用户 → 创建 AccessKey；附加 **AliyunOSSReadOnlyAccess**（只读）。禁止主账号 AK。建议 90 天轮换。

## 最小权限

AliyunOSSReadOnlyAccess（只读），包含 `oss:Get*`、`oss:List*`。

## AI 对用户的标准话术

> 要使用「阿里云 OSS」的存储桶能力，需要一次只读接入：在 RAM 里给用户附加 AliyunOSSReadOnlyAccess，不要用主账号 AK。请你在本机终端执行 `aliyun configure` 自行登录，密钥不经过聊天、不落仓库。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：aliyun-cli，执行 `aliyun configure`（凭证由 CLI 自己管理）；
2. macOS 钥匙串（服务名与自检脚本一致，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.aliyun-oss-access-key-id -w       # ALIBABA_CLOUD_ACCESS_KEY_ID
security add-generic-password -a "$USER" -s ai-os.aliyun-oss-access-key-secret -w   # ALIBABA_CLOUD_ACCESS_KEY_SECRET
security add-generic-password -a "$USER" -s ai-os.aliyun-oss-region -w              # ALIBABA_CLOUD_REGION，可跳过
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export ALIBABA_CLOUD_ACCESS_KEY_ID=...
export ALIBABA_CLOUD_ACCESS_KEY_SECRET=...
export ALIBABA_CLOUD_REGION=...
```

## 验证

```bash
./integrations/aliyun-oss/check.sh
```

期望输出 `ALIYUN-OSS 就绪`，退出码 0。自检调用的是只读命令 `aliyun oss ls`，用于列出存储桶。

## 常见故障

| 自检输出 | 退出码 | 含义 | 处理 |
|---|---|---|---|
| `未安装 aliyun-cli` | 3 | 缺 CLI（可忽略，装了就消） | 安装 aliyun-cli 后 `aliyun configure` |
| `未配置或凭证失效` | 2 | 没有凭证，或 AK 无效、过期 | 重新 `aliyun configure`；确认附加的是 `AliyunOSSReadOnlyAccess` |
| `检测失败` | 4 | 当前 aliyun-cli 没有 oss 子命令、权限不足或网络失败 | 升级 aliyun-cli；确认 RAM 用户有 `oss:ListBuckets` |

## 红线

- 默认只读；写权限单独申请、单独说明；
- 密钥不进仓库、不进聊天记录、不进任务书；
- 自检只列存储桶，不上传、不删除。
