# 接入腾讯云 CLS 日志服务

## 什么时候需要

BUG 维护场景包要查线上日志（SearchLog）时。

## 申请入口

1. 腾讯云控制台 → 访问管理 → 用户 → 新建子用户（或给现有子用户）；
2. 策略只勾 **QcloudCLSReadOnlyAccess**（只读）。严禁直接使用主账号密钥；
3. 生成 SecretId / SecretKey，建议 90 天轮换。

## AI 对用户的标准话术

> 查日志需要腾讯云的只读密钥。请在访问管理里给子用户绑定 QcloudCLSReadOnlyAccess（只读），不要用主账号密钥。拿到 SecretId/SecretKey 后，建议你在本机终端执行 `tccli configure` 自行登录，密钥不经过聊天；如果让我代存，我只写进系统钥匙串，不落任何文件。

## 落盘方式（按优先级）

1. CLI 登录（推荐）：`pip install tccli && tccli configure`；
2. 环境变量：`TENCENTCLOUD_SECRET_ID`、`TENCENTCLOUD_SECRET_KEY`、`TENCENTCLOUD_REGION`；
3. 钥匙串（服务名 ai-os.tencent-cls，两个条目分别存 id/key）。

## 验证

```bash
./integrations/tencent-cls/check.sh ap-beijing
```
