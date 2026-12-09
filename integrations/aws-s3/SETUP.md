# 接入亚马逊云 S3 对象存储

## 用途

列出账号下的存储桶，并只读查看桶内对象。和日志能力分开：日志检索不在这个接入包里。

## 申请入口

1. AWS 控制台 → IAM → 用户 → 创建用户（或选现有 IAM 用户）；
2. 附加托管策略 **AmazonS3ReadOnlyAccess**（只读）；
3. 为该 IAM 用户创建访问密钥。严禁使用根账号访问密钥。建议 90 天轮换。

## 最小权限

AmazonS3ReadOnlyAccess（只读）。写权限、删桶、改桶策略都要单独申请、单独说明。

## AI 对用户的标准话术

> 要使用「亚马逊云 S3」的存储桶能力，需要一次只读接入：在 IAM 里给子用户附加 AmazonS3ReadOnlyAccess，不要用根账号密钥。请你在本机终端执行 `aws configure` 自行登录，密钥不经过聊天、不落仓库。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：安装 [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) 后执行 `aws configure`；
2. macOS 钥匙串（服务名与自检脚本一致，逐条提示输入）：

```bash
security add-generic-password -a "$USER" -s ai-os.aws-s3-access-key-id -w       # AWS_ACCESS_KEY_ID
security add-generic-password -a "$USER" -s ai-os.aws-s3-secret-access-key -w   # AWS_SECRET_ACCESS_KEY
security add-generic-password -a "$USER" -s ai-os.aws-s3-region -w              # AWS_DEFAULT_REGION，可跳过
```

3. 环境变量（写入 `~/.zshrc`，安全性最低）：

```bash
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_DEFAULT_REGION=...
```

## 验证

```bash
./integrations/aws-s3/check.sh
```

期望输出 `AWS-S3 就绪`，退出码 0。自检调用的是只读接口 `aws s3api list-buckets`。

## 常见故障

| 自检输出 | 退出码 | 含义 | 处理 |
|---|---|---|---|
| `未安装 aws-cli` | 3 | 缺 CLI（可忽略，装了就消） | 安装 AWS CLI 后 `aws configure` |
| `未配置或凭证失效` | 2 | 没有凭证，或密钥无效、过期 | 重新 `aws configure`；确认 IAM 用户附加的是 `AmazonS3ReadOnlyAccess` |
| `检测失败` | 4 | 权限不足、网络或接口失败 | 确认该用户有 `s3:ListAllMyBuckets`；公司网络需放通 AWS API |

## 红线

- 默认只读；写权限单独申请、单独说明；
- 密钥不进仓库、不进聊天记录、不进任务书；
- 自检只列存储桶，不上传、不删除、不改桶策略。
