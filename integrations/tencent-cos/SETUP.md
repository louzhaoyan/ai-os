# 接入腾讯云 COS 对象存储

## 用途

列出账号下的存储桶，并只读查看桶内对象。腾讯云 CLS 日志仍是单独的接入包，这里只补存储桶。

## 申请入口

1. 腾讯云控制台 → 访问管理 → 用户 → 新建子用户（或给现有子用户）；
2. 策略只勾 **QcloudCOSReadOnlyAccess**（只读）。严禁直接使用主账号密钥；
3. 生成 SecretId / SecretKey，建议 90 天轮换。

## 最小权限

QcloudCOSReadOnlyAccess（只读）。列出账号下存储桶需要 `cos:GetService`。

## AI 对用户的标准话术

> 要使用「腾讯云 COS」的存储桶能力，需要一次只读接入：在访问管理里给子用户绑定 QcloudCOSReadOnlyAccess，不要用主账号密钥。请你在本机终端执行 `coscli config init` 自行配置，密钥不经过聊天、不落仓库。

## 落盘方式

1. 安装 [COSCLI](https://cloud.tencent.com/document/product/436/63144)；
2. 本机执行 `coscli config init`，按提示写入子用户的 SecretId / SecretKey。配置默认保存在 `~/.cos.yaml`，由 COSCLI 管理。

## 验证

```bash
./integrations/tencent-cos/check.sh
```

期望输出 `TENCENT-COS 就绪`，退出码 0。自检调用的是只读命令 `coscli ls`，不带桶名时列出当前账号下的存储桶。

## 常见故障

| 自检输出 | 退出码 | 含义 | 处理 |
|---|---|---|---|
| `未安装 coscli` | 3 | 缺 CLI（可忽略，装了就消） | 按官方文档安装 COSCLI |
| `未配置` | 2 | 本机还没有 `~/.cos.yaml` | 执行 `coscli config init` |
| `密钥无效或过期` | 2 | 凭证错、过期，或子用户没绑只读策略 | 重新 `coscli config init`；确认绑的是 `QcloudCOSReadOnlyAccess` |
| `检测失败` | 4 | 网络或权限问题 | 确认子用户有 `cos:GetService`；公司网络需放通 COS API |

## 红线

- 默认只读；写权限单独申请、单独说明；
- 密钥不进仓库、不进聊天记录、不进任务书；
- 自检在没有配置文件时不启动交互式初始化，避免卡住体检。
